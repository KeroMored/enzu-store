import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/repositories/order_repository.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../data/models/cart_model.dart';
import '../../../../data/models/order_line_item_model.dart';
import '../../../../data/models/shipping_address_model.dart';
import '../../../../data/models/shipping_config_model.dart';
import '../../../../data/models/payment_model.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final OrderRepository _orderRepository;
  final ProductRepository _productRepository;
  final ShippingConfigModel _shippingConfig;
  final _uuid = const Uuid();

  CheckoutCubit(
    this._orderRepository,
    this._productRepository, {
    ShippingConfigModel? shippingConfig,
  }) : _shippingConfig = shippingConfig ?? ShippingConfigModel.defaultConfig(),
       super(CheckoutInitial());

  /// Calculate totals based on cart and shipping address
  Future<void> calculateTotals({
    required CartModel cart,
    required String governorate,
  }) async {
    emit(CheckoutLoading());

    try {
      // Calculate subtotal from cart
      final subtotal = cart.subtotal;
      final totalDiscount = cart.totalDiscount;

      // Calculate shipping fee
      final shippingFee = _shippingConfig.calculateFee(governorate, subtotal);

      // Calculate total
      final total = subtotal + shippingFee;

      emit(
        CheckoutReady(
          subtotal: subtotal,
          totalDiscount: totalDiscount,
          shippingFee: shippingFee,
          total: total,
        ),
      );
    } catch (e) {
      emit(CheckoutError('فشل في حساب الإجمالي: $e'));
    }
  }

  /// Place order with validation and atomic transaction
  Future<void> placeOrder({
    required CartModel cart,
    required ShippingAddressModel shippingAddress,
    required PaymentMethod paymentMethod,
    String? customerId,
    String? customerNotes,
  }) async {
    if (cart.isEmpty) {
      emit(CheckoutError('السلة فارغة'));
      return;
    }

    emit(CheckoutProcessing());

    try {
      // 1. Fetch fresh product data and validate
      final orderItems = <OrderLineItemModel>[];
      double subtotal = 0;
      double totalDiscount = 0;

      for (final cartItem in cart.items) {
        final product = await _productRepository.getProductById(
          cartItem.productId,
        );

        if (product == null) {
          throw Exception('المنتج ${cartItem.name} غير متوفر');
        }

        if (!product.isInStock) {
          throw Exception('المنتج ${product.name} غير متوفر حالياً');
        }

        if (product.stock < cartItem.quantity) {
          throw Exception(
            'المنتج ${product.name} غير متوفر بالكمية المطلوبة. متوفر: ${product.stock}',
          );
        }

        // Use authoritative price from database
        final unitPrice = product.discountPrice ?? product.price;
        // Guests never see the cost price (product_costs is admin only), so
        // an order no longer snapshots it; profit is worked out in the admin
        // reports from product_costs.
        final unitCost = product.costPrice ?? 0.0;
        final discount = product.discountPrice != null
            ? product.price - product.discountPrice!
            : 0.0;

        final orderItem = OrderLineItemModel(
          productId: product.id ?? '',
          productName: product.name,
          productNameAr: product.nameAr,
          sku: product.sku,
          selectedVariant: cartItem.selectedVariant,
          quantity: cartItem.quantity,
          unitPrice: unitPrice,
          unitCost: unitCost,
          imageUrl: cartItem.imageUrl,
          discount: discount,
        );

        orderItems.add(orderItem);
        subtotal += orderItem.lineTotal;
        totalDiscount += orderItem.discountTotal;
      }

      // 2. Calculate shipping
      final shippingFee = _shippingConfig.calculateFee(
        shippingAddress.governorate,
        subtotal,
      );

      // 3. Calculate total
      final total = subtotal + shippingFee;

      // 4. Create payment model
      final payment = PaymentModel(
        method: paymentMethod,
        status: PaymentStatus.pending,
        amount: total,
        currency: 'EGP',
      );

      // 5. Generate idempotency key
      final idempotencyKey = _uuid.v4();

      // 6. Create order with atomic transaction
      final order = await _orderRepository.createOrder(
        shippingAddress: shippingAddress,
        items: orderItems,
        payment: payment,
        subtotal: subtotal,
        totalDiscount: totalDiscount,
        shippingFee: shippingFee,
        total: total,
        idempotencyKey: idempotencyKey,
        customerId: customerId,
        customerNotes: customerNotes,
      );

      emit(CheckoutSuccess(order));
    } catch (e) {
      emit(CheckoutError('فشل في إنشاء الطلب: $e'));
    }
  }

  /// Reset to initial state
  void reset() {
    emit(CheckoutInitial());
  }
}
