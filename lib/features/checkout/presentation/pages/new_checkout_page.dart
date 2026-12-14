import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../data/repositories/order_repository.dart';
import '../../../../data/repositories/cart_repository.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../data/repositories/coupon_repository.dart';
import '../../../../data/repositories/shipping_repository.dart';
import '../../../../data/models/app_settings_model.dart';
import '../../../../data/models/shipping_address_model.dart';
import '../../../../data/models/order_line_item_model.dart';
import '../../../../data/models/payment_model.dart';
import '../../../../data/models/coupon_model.dart';
import '../../../../data/models/shipping_zone_model.dart';
import '../widgets/coupon_input_widget.dart';

class NewCheckoutPage extends StatefulWidget {
  const NewCheckoutPage({super.key});

  @override
  State<NewCheckoutPage> createState() => _NewCheckoutPageState();
}

class _NewCheckoutPageState extends State<NewCheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _alternatePhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _notesController = TextEditingController();

  String _paymentMethod = 'cod'; // cod, visa, mastercard
  String _shippingMethod = 'standard';
  late CartRepository _cartRepo;
  late ShippingRepository _shippingRepo;
  CouponModel? _appliedCoupon; // Applied coupon
  String? _selectedGovernorate; // Selected governorate
  double? _shippingFee; // Shipping fee (null until governorate is selected)
  bool _isLoadingShippingFee = false; // Loading state for shipping fee

  /// One key per checkout page, created once: a double tap or a retry after a
  /// network error replays the same order instead of creating a second one.
  /// The createOrder function uses it as the order's document id.
  late final String _idempotencyKey = const Uuid().v4();

  @override
  void initState() {
    super.initState();
    _cartRepo = context.read<CartRepository>();
    _shippingRepo = ShippingRepository();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _alternatePhoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final cartItems = _cartRepo.getCartItems();

    // إذا السلة فاضية، نرجع للصفحة الرئيسية
    if (cartItems.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('السلة فارغة! أضف منتجات أولاً'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: isMobile
            ? _buildMobileLayout(context, cartItems)
            : _buildDesktopLayout(context, cartItems),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => context.go('/'),
      ),
      title: Text('إتمام الطلب', style: AppTextStyles.titleLarge),
    );
  }

  // ==================== Mobile Layout ====================
  Widget _buildMobileLayout(BuildContext context, List<CartItem> cartItems) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOrderSummaryCard(context, cartItems, true),
          const SizedBox(height: 24),
          _buildShippingForm(context, true),
          const SizedBox(height: 24),
          _buildPaymentSection(context, true),
          const SizedBox(height: 32),
          _buildCheckoutButton(context, true),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ==================== Desktop Layout ====================
  Widget _buildDesktopLayout(BuildContext context, List<CartItem> cartItems) {
    return Padding(
      padding: const EdgeInsets.all(64),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Side - Form
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildShippingForm(context, false),
                const SizedBox(height: 32),
                _buildPaymentSection(context, false),
              ],
            ),
          ),
          const SizedBox(width: 48),

          // Right Side - Order Summary
          Expanded(
            flex: 1,
            child: Column(
              children: [
                _buildOrderSummaryCard(context, cartItems, false),
                const SizedBox(height: 24),
                _buildCheckoutButton(context, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== Order Summary Card ====================
  Widget _buildOrderSummaryCard(BuildContext context, List<CartItem> cartItems, bool isMobile) {
    final couponRepo = context.read<CouponRepository>();
    final subtotal = _cartRepo.totalPrice;

    // Use selected governorate shipping fee or null if not selected
    final shippingCost = _selectedGovernorate != null ? _shippingFee : null;
    
    // Calculate discount based on applied coupon
    double discount = 0.0;
    double finalShippingCost = shippingCost ?? 0.0;
    
    if (_appliedCoupon != null && shippingCost != null) {
      switch (_appliedCoupon!.type) {
        case CouponType.freeShipping:
          // شحن مجاني فقط للطلبات فوق 750 جنيه
          if (subtotal >= 750.0) {
            finalShippingCost = 0.0;
            discount = shippingCost;
          }
          break;
        case CouponType.discount5Percent:
          discount = subtotal * 0.05;
          break;
        case CouponType.discount8Percent:
          discount = subtotal * 0.08;
          break;
        case CouponType.discount30Fixed:
          discount = 30.0;
          break;
        case CouponType.discount40Fixed:
          discount = 40.0;
          break;
        case CouponType.discount50Fixed:
          discount = 50.0;
          break;
        case CouponType.discount60Fixed:
          discount = 60.0;
          break;
        case CouponType.discount75Fixed:
          discount = subtotal >= 1000.0 ? 75.0 : 0.0;
          break;
      }
    }
    
    final total = shippingCost != null 
        ? subtotal + finalShippingCost - discount 
        : null; // null if governorate not selected

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_bag, color: AppColors.primaryAccent, size: 24),
                  const SizedBox(width: 12),
                  Text('ملخص الطلب', style: AppTextStyles.titleLarge),
                  const Spacer(),
                  Text(
                    '${cartItems.length} منتج',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Cart Items - Show each item with its color
              ...cartItems.expand((item) {
                // If no colors selected, show as single item
                if (item.selectedColors.every((c) => c == null)) {
                  return [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildCartItem(
                        item.product.nameAr,
                        item.product.primaryImage ?? '',
                        item.product.price,
                        item.quantity,
                        null, // No color
                        () {
                          setState(() {
                            _cartRepo.removeFromCart(item.product.id);
                          });
                        },
                      ),
                    ),
                  ];
                }
                
                // Show each item with its color
                return item.selectedColors.asMap().entries.map((entry) {
                  final index = entry.key;
                  final color = entry.value;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildCartItem(
                      item.product.nameAr,
                      item.product.primaryImage ?? '',
                      item.product.price,
                      1, // Each entry is 1 item
                      color,
                      () {
                        setState(() {
                          _cartRepo.removeFromCart(item.product.id);
                        });
                      },
                    ),
                  );
                }).toList();
              }),

              const Divider(height: 32),

              // Subtotal
              _buildPriceRow('المجموع الفرعي', subtotal),
              const SizedBox(height: 12),
              
              // Shipping - Show message or price
              if (shippingCost == null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الشحن', style: AppTextStyles.bodyMedium),
                    Expanded(
                      child: Text(
                        'يُحسب حسب المحافظة',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),
                  ],
                )
              else
                _buildPriceRow('الشحن', _appliedCoupon?.type == CouponType.freeShipping ? 0.0 : shippingCost),
              
              // Discount row
              if (_appliedCoupon != null && discount > 0) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الخصم (${_appliedCoupon!.description})',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                    Text(
                      '- ${discount.toStringAsFixed(0)} ${AppConstants.currencySymbolAr}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
              
              // Warning for free shipping if order < 750
              if (_appliedCoupon != null && 
                  _appliedCoupon!.type == CouponType.freeShipping && 
                  subtotal < 750.0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange, width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'الشحن المجاني متاح للطلبات فوق 750 جنيه. أضف منتجات بقيمة ${(750 - subtotal).toStringAsFixed(0)} جنيه للحصول على الشحن المجاني!',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.orange.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Coupon Input Widget - HIDDEN
              // TODO: Re-enable later
              // CouponInputWidget(
              //   couponRepository: couponRepo,
              //   subtotal: subtotal,
              //   onCouponApplied: (coupon) {
              //     setState(() {
              //       _appliedCoupon = coupon;
              //     });
              //   },
              // ),
              
              const Divider(height: 24),

              // Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('الإجمالي', style: AppTextStyles.titleLarge),
                  if (total != null)
                    Text(
                      '${total.toStringAsFixed(0)} ${AppConstants.currencySymbolAr}',
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    Text(
                      'سيتم الحساب',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ],
          ),
    );
  }

  Widget _buildCartItem(String name, String imageUrl, double price, int quantity, String? color, VoidCallback onRemove) {
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColors.primaryLight,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.image, color: AppColors.primaryAccent);
                    },
                  )
                : const Icon(Icons.image, color: AppColors.primaryAccent),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (color != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryAccent),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.palette,
                        size: 14,
                        color: AppColors.primaryAccent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        color,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                'الكمية: $quantity',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${(price * quantity).toStringAsFixed(0)} ${AppConstants.currencySymbolAr}',
              style: AppTextStyles.titleSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: onRemove,
              child: const Icon(
                Icons.delete_outline,
                color: AppColors.error,
                size: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          '${amount.toStringAsFixed(0)} ${AppConstants.currencySymbolAr}',
          style: AppTextStyles.bodyMedium,
        ),
      ],
    );
  }

  // ==================== Shipping Form ====================
  Widget _buildShippingForm(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('بيانات المستلم', style: AppTextStyles.titleLarge),
            const SizedBox(height: 24),

            // Full Name
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'الاسم الكامل *',
                hintText: 'أدخل اسمك الكامل',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال الاسم';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone Number
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'رقم الهاتف *',
                hintText: '01XXXXXXXXX',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال رقم الهاتف';
                }
                if (value.length != 11) {
                  return 'رقم الهاتف يجب أن يكون 11 رقم';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Alternate Phone Number (Optional)
            TextFormField(
              controller: _alternatePhoneController,
              decoration: InputDecoration(
                labelText: 'رقم هاتف اخر (اختياري)',
                hintText: '01XXXXXXXXX',
                prefixIcon: const Icon(Icons.phone_android),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              validator: (value) {
                // Only validate if user entered something
                if (value != null && value.isNotEmpty && value.length != 11) {
                  return 'رقم الهاتف يجب أن يكون 11 رقم';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            const SizedBox(height: 24),

            // Address Section
            Text('عنوان التوصيل', style: AppTextStyles.titleMedium),
            const SizedBox(height: 16),

            // City/Governorate Dropdown
            DropdownButtonFormField<String>(
              value: _selectedGovernorate,
              decoration: InputDecoration(
                labelText: 'المحافظة *',
                prefixIcon: const Icon(Icons.location_city),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: EgyptGovernorates.all.map((governorate) {
                return DropdownMenuItem(
                  value: governorate,
                  child: Text(governorate),
                );
              }).toList(),
              onChanged: (value) async {
                if (value != null) {
                  // Show loading state
                  setState(() {
                    _isLoadingShippingFee = true;
                    _selectedGovernorate = value;
                    _cityController.text = value;
                  });
                  
                  try {
                    // Get shipping fee for selected governorate from Firebase
                    final fee = await _shippingRepo.getShippingFee(value);
                    
                    if (mounted) {
                      setState(() {
                        _shippingFee = fee;
                        _isLoadingShippingFee = false;
                      });
                    }
                  } catch (e) {
                    if (mounted) {
                      setState(() {
                        _isLoadingShippingFee = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('خطأ في تحميل سعر الشحن: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء اختيار المحافظة';
                }
                return null;
              },
            ),
            if (_selectedGovernorate != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_shipping,
                      color: AppColors.primaryAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    if (_isLoadingShippingFee)
                      Row(
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryAccent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'جاري تحميل سعر الشحن...',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primaryAccent,
                            ),
                          ),
                        ],
                      )
                    else if (_shippingFee != null)
                      Text(
                        'سعر الشحن: ${_shippingFee!.toStringAsFixed(0)} جنيه',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Full Address
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'العنوان بالتفصيل *',
                hintText: 'رقم المنزل، الشارع، الحي...',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال العنوان';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                hintText: 'أي ملاحظات للتوصيل...',
                prefixIcon: const Icon(Icons.note),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Payment Section ====================
  Widget _buildPaymentSection(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('طريقة الدفع', style: AppTextStyles.titleLarge),
          const SizedBox(height: 20),

          // Cash on Delivery
          _buildPaymentOption(
            'cod',
            'الدفع عند الاستلام',
            'ادفع نقداً عند استلام الطلب',
            Icons.payments,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(
    String value,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = _paymentMethod == value;

    return InkWell(
      onTap: () {
        setState(() {
          _paymentMethod = value;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primaryAccent : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryAccent : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : AppColors.primaryAccent,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primaryAccent,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  // ==================== Checkout Button ====================
  Widget _buildCheckoutButton(BuildContext context, bool isMobile) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _processCheckout(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryAccent,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: isMobile ? 16 : 20),
          textStyle: isMobile ? AppTextStyles.titleMedium : AppTextStyles.titleLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 2,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 22),
            SizedBox(width: 8),
            Text('تأكيد وإتمام الطلب'),
          ],
        ),
      ),
    );
  }

  void _processCheckout(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if governorate is selected
    if (_selectedGovernorate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار المحافظة لحساب تكلفة الشحن'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final orderRepo = context.read<OrderRepository>();
      final cartItems = _cartRepo.getCartItems();
      
      // Use the shipping fee from selected governorate
      final shippingFee = _shippingFee ?? 0.0;
      
      // Calculate totals
      final subtotal = _cartRepo.totalPrice;
      final total = subtotal + shippingFee;
      
      // Create shipping address
      final shippingAddress = ShippingAddressModel(
        fullName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        governorate: _cityController.text,
        cityOrArea: '', // Can be added later
        detailedAddress: _addressController.text.trim(),
        secondaryPhone: _alternatePhoneController.text.trim().isEmpty 
            ? null 
            : _alternatePhoneController.text.trim(),
        deliveryInstructions: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
      );
      
      // Create order line items from cart
      final orderItems = <OrderLineItemModel>[];
      for (final cartItem in cartItems) {
        // If no colors selected, add as single item
        if (cartItem.selectedColors.every((c) => c == null)) {
          orderItems.add(
            OrderLineItemModel(
              productId: cartItem.product.id!,
              productName: cartItem.product.name,
              productNameAr: cartItem.product.nameAr,
              sku: cartItem.product.sku,
              selectedVariant: null,
              quantity: cartItem.quantity,
              unitPrice: cartItem.product.price,
              unitCost: cartItem.product.costPrice ?? 0,
              imageUrl: cartItem.product.primaryImage,
            ),
          );
        } else {
          // Add each selected color as separate line item
          for (final color in cartItem.selectedColors) {
            if (color != null) {
              orderItems.add(
                OrderLineItemModel(
                  productId: cartItem.product.id!,
                  productName: cartItem.product.name,
                  productNameAr: cartItem.product.nameAr,
                  sku: cartItem.product.sku,
                  selectedVariant: color,
                  quantity: 1,
                  unitPrice: cartItem.product.price,
                  unitCost: cartItem.product.costPrice ?? 0,
                  imageUrl: cartItem.product.primaryImage,
                ),
              );
            }
          }
        }
      }
      
      // Create payment model
      final payment = PaymentModel(
        method: PaymentMethod.cashOnDelivery,
        status: PaymentStatus.pending,
        amount: total,
        currency: 'EGP',
      );
      
      // Calculate discount from applied coupon
      double discount = 0.0;
      
      if (_appliedCoupon != null) {
        switch (_appliedCoupon!.type) {
          case CouponType.freeShipping:
            discount = _shippingFee ?? 0.0;
            break;
          case CouponType.discount5Percent:
            discount = subtotal * 0.05;
            break;
          case CouponType.discount8Percent:
            discount = subtotal * 0.08;
            break;
          case CouponType.discount30Fixed:
            discount = 30.0;
            break;
          case CouponType.discount40Fixed:
            discount = 40.0;
            break;
          case CouponType.discount50Fixed:
            discount = 50.0;
            break;
          case CouponType.discount60Fixed:
            discount = 60.0;
            break;
          case CouponType.discount75Fixed:
            discount = subtotal >= 1000.0 ? 75.0 : 0.0;
            break;
        }
      }
      
      // Create order
      final order = await orderRepo.createOrder(
        shippingAddress: shippingAddress,
        items: orderItems,
        payment: payment,
        subtotal: subtotal,
        totalDiscount: discount,
        shippingFee: shippingFee,
        total: total,
        idempotencyKey: _idempotencyKey,
        customerNotes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
        appliedCouponId: _appliedCoupon?.id, // ✨ إرسال معرف الكوبون
      );
      
      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      
      // Clear cart
      _cartRepo.clearCart();
      
      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم إرسال طلبك بنجاح! رقم الطلب: ${order.orderNumber}'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 4),
          ),
        );

        // Redirect to home
        Future.delayed(const Duration(seconds: 2), () {
          if (context.mounted) {
            context.go('/');
          }
        });
      }
    } on OrderCreationException catch (e) {
      // The function refused the order (price changed, out of stock, ...).
      // Its Arabic message is what the customer needs to read.
      if (context.mounted) {
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }
}
