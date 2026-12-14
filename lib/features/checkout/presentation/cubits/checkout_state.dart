import '../../../../data/models/order_model.dart';

abstract class CheckoutState {}

class CheckoutInitial extends CheckoutState {}

class CheckoutLoading extends CheckoutState {}

class CheckoutCalculating extends CheckoutState {
  final double subtotal;
  final double shippingFee;
  final double total;

  CheckoutCalculating({
    required this.subtotal,
    required this.shippingFee,
    required this.total,
  });
}

class CheckoutReady extends CheckoutState {
  final double subtotal;
  final double totalDiscount;
  final double shippingFee;
  final double total;

  CheckoutReady({
    required this.subtotal,
    required this.totalDiscount,
    required this.shippingFee,
    required this.total,
  });
}

class CheckoutProcessing extends CheckoutState {}

class CheckoutSuccess extends CheckoutState {
  final OrderModel order;

  CheckoutSuccess(this.order);
}

class CheckoutError extends CheckoutState {
  final String message;

  CheckoutError(this.message);
}
