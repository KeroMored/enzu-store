import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../data/models/shipping_address_model.dart';
import '../../../../data/models/payment_model.dart';
import '../../../cart/presentation/cubits/cart_cubit.dart';
import '../../../cart/presentation/cubits/cart_state.dart';
import '../cubits/checkout_cubit.dart';
import '../cubits/checkout_state.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _secondaryPhoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _deliveryInstructionsController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedGovernorate;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cashOnDelivery;

  // Egyptian governorates
  final List<String> _governorates = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'الدقهلية',
    'الغربية',
    'القليوبية',
    'المنوفية',
    'البحيرة',
    'الشرقية',
    'كفر الشيخ',
    'أسيوط',
    'سوهاج',
    'قنا',
    'الأقصر',
    'أسوان',
  ];

  @override
  void initState() {
    super.initState();
    // Load cart
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cartCubit = context.read<CartCubit>();
      if (cartCubit.currentCart.isEmpty) {
        cartCubit.initialize();
      }
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _secondaryPhoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _deliveryInstructionsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('إتمام الطلب', style: AppTextStyles.titleLarge),
      ),
      body: BlocListener<CheckoutCubit, CheckoutState>(
        listener: (context, state) {
          if (state is CheckoutSuccess) {
            // Clear cart
            context.read<CartCubit>().clearCart();

            // Navigate to confirmation page
            context.pushReplacement('/order-confirmation/${state.order.id}');
          }

          if (state is CheckoutError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            if (cartState is CartLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryAccent,
                ),
              );
            }

            if (cartState is CartEmpty) {
              return _buildEmptyCart();
            }

            if (cartState is! CartLoaded) {
              return const SizedBox.shrink();
            }

            final cart = cartState.cart;
            final isMobile = AppBreakpoints.isMobile(context);

            if (isMobile) {
              return _buildMobileLayout(cart);
            } else {
              return _buildDesktopLayout(cart);
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'السلة فارغة',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('العودة للصفحة الرئيسية'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout(dynamic cart) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCheckoutForm(),
          const SizedBox(height: AppSpacing.lg),
          _buildOrderSummary(cart),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(dynamic cart) {
    return ResponsiveContainer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: _buildCheckoutForm()),
            const SizedBox(width: AppSpacing.xxl),
            SizedBox(width: 400, child: _buildOrderSummary(cart)),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutForm() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('معلومات التوصيل', style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.lg),

            // Full Name
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(
                labelText: 'الاسم بالكامل',
                hintText: 'مثال: أحمد محمد علي',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'الرجاء إدخال الاسم';
                }
                if (value.trim().length < 3) {
                  return 'الاسم قصير جداً';
                }
                return null;
              },
              onChanged: (_) => _calculateTotals(),
            ),
            const SizedBox(height: AppSpacing.md),

            // Phone Number
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                hintText: '01XXXXXXXXX',
                prefixText: '+20 ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'الرجاء إدخال رقم الهاتف';
                }
                // Egyptian phone validation
                final phone = value.trim();
                if (!RegExp(r'^01[0-2,5]{1}[0-9]{8}$').hasMatch(phone)) {
                  return 'رقم هاتف غير صحيح';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Secondary Phone (optional)
            TextFormField(
              controller: _secondaryPhoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم هاتف إضافي (اختياري)',
                hintText: '01XXXXXXXXX',
                prefixText: '+20 ',
              ),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final phone = value.trim();
                  if (!RegExp(r'^01[0-2,5]{1}[0-9]{8}$').hasMatch(phone)) {
                    return 'رقم هاتف غير صحيح';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Governorate
            DropdownButtonFormField<String>(
              value: _selectedGovernorate,
              decoration: const InputDecoration(labelText: 'المحافظة'),
              items: _governorates.map((gov) {
                return DropdownMenuItem(value: gov, child: Text(gov));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGovernorate = value;
                });
                _calculateTotals();
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء اختيار المحافظة';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // City/Area
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'المدينة/المنطقة',
                hintText: 'مثال: مدينة نصر',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'الرجاء إدخال المدينة أو المنطقة';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Detailed Address
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'العنوان التفصيلي',
                hintText: 'الشارع، رقم المبنى، رقم الشقة، علامات مميزة',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'الرجاء إدخال العنوان التفصيلي';
                }
                if (value.trim().length < 10) {
                  return 'الرجاء إدخال عنوان أكثر تفصيلاً';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Delivery Instructions (optional)
            TextFormField(
              controller: _deliveryInstructionsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'ملاحظات التوصيل (اختياري)',
                hintText: 'مثال: الاتصال قبل الوصول، التوصيل للبواب',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Payment Method
            Text('طريقة الدفع', style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.md),

            _buildPaymentMethodTile(
              PaymentMethod.cashOnDelivery,
              'الدفع عند الاستلام',
              Icons.money,
            ),

            const SizedBox(height: AppSpacing.xl),

            // Customer Notes (optional)
            Text('ملاحظات إضافية (اختياري)', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'أي ملاحظات تريد إضافتها للطلب',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(
    PaymentMethod method,
    String title,
    IconData icon,
  ) {
    final isSelected = _selectedPaymentMethod == method;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.background,
          border: Border.all(
            color: isSelected ? AppColors.primaryAccent : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.primaryAccent
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isSelected
                      ? AppColors.primaryAccent
                      : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.primaryAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(dynamic cart) {
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, checkoutState) {
        double? shippingFee;
        double? total;

        if (checkoutState is CheckoutReady) {
          shippingFee = checkoutState.shippingFee;
          total = checkoutState.total;
        }

        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ملخص الطلب', style: AppTextStyles.headlineSmall),
              const SizedBox(height: AppSpacing.lg),

              _buildSummaryRow(
                'المجموع الفرعي',
                '${cart.subtotal.toStringAsFixed(2)} ${AppConstants.currencySymbolAr}',
              ),

              if (cart.totalDiscount > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                _buildSummaryRow(
                  'الخصم',
                  '-${cart.totalDiscount.toStringAsFixed(2)} ${AppConstants.currencySymbolAr}',
                  valueColor: AppColors.success,
                ),
              ],

              const SizedBox(height: AppSpacing.sm),
              _buildSummaryRow(
                'الشحن',
                shippingFee != null
                    ? shippingFee == 0
                          ? 'مجاني'
                          : '${shippingFee.toStringAsFixed(2)} ${AppConstants.currencySymbolAr}'
                    : 'يتم الحساب',
                valueColor: shippingFee == 0 ? AppColors.success : null,
              ),

              const Divider(height: AppSpacing.lg * 2),

              _buildSummaryRow(
                'المجموع الكلي',
                total != null
                    ? '${total.toStringAsFixed(2)} ${AppConstants.currencySymbolAr}'
                    : '${cart.total.toStringAsFixed(2)} ${AppConstants.currencySymbolAr}',
                labelStyle: AppTextStyles.titleLarge,
                valueStyle: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.primaryAccent,
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              SizedBox(
                height: 48,
                child: BlocBuilder<CheckoutCubit, CheckoutState>(
                  builder: (context, state) {
                    final isProcessing = state is CheckoutProcessing;

                    return ElevatedButton(
                      onPressed: isProcessing ? null : _submitOrder,
                      child: isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textInverse,
                              ),
                            )
                          : const Text('تأكيد الطلب'),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    TextStyle? labelStyle,
    TextStyle? valueStyle,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style:
              labelStyle ??
              AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style:
              valueStyle ??
              AppTextStyles.titleSmall.copyWith(color: valueColor),
        ),
      ],
    );
  }

  void _calculateTotals() {
    if (_selectedGovernorate == null) return;

    final cartCubit = context.read<CartCubit>();
    if (cartCubit.currentCart.isEmpty) return;

    context.read<CheckoutCubit>().calculateTotals(
      cart: cartCubit.currentCart,
      governorate: _selectedGovernorate!,
    );
  }

  void _submitOrder() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final shippingAddress = ShippingAddressModel(
      fullName: _fullNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      secondaryPhone: _secondaryPhoneController.text.trim().isEmpty
          ? null
          : _secondaryPhoneController.text.trim(),
      governorate: _selectedGovernorate!,
      cityOrArea: _cityController.text.trim(),
      detailedAddress: _addressController.text.trim(),
      deliveryInstructions: _deliveryInstructionsController.text.trim().isEmpty
          ? null
          : _deliveryInstructionsController.text.trim(),
    );

    final cartCubit = context.read<CartCubit>();

    context.read<CheckoutCubit>().placeOrder(
      cart: cartCubit.currentCart,
      shippingAddress: shippingAddress,
      paymentMethod: _selectedPaymentMethod,
      customerNotes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );
  }
}
