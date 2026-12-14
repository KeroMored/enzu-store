import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../data/repositories/coupon_repository.dart';
import '../../../../data/models/coupon_model.dart';

class CouponInputWidget extends StatefulWidget {
  final Function(CouponModel?) onCouponApplied;
  final CouponRepository couponRepository;
  final double subtotal; // ✨ المجموع الفرعي للتحقق من الشروط

  const CouponInputWidget({
    super.key,
    required this.onCouponApplied,
    required this.couponRepository,
    required this.subtotal,
  });

  @override
  State<CouponInputWidget> createState() => _CouponInputWidgetState();
}

class _CouponInputWidgetState extends State<CouponInputWidget> {
  final _couponController = TextEditingController();
  bool _isValidating = false;
  CouponModel? _appliedCoupon;
  String? _errorMessage;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _validateCoupon() async {
    final code = _couponController.text.trim();
    
    if (code.isEmpty) {
      setState(() {
        _errorMessage = 'أدخل كود الكوبون';
      });
      return;
    }

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    try {
      final coupon = await widget.couponRepository.getCouponByCode(code);

      if (coupon == null) {
        setState(() {
          _errorMessage = 'كود غير صالح أو تم استخدامه من قبل';
          _isValidating = false;
        });
        return;
      }

      if (!coupon.isValid) {
        setState(() {
          _errorMessage = coupon.isUsed 
              ? '❌ هذا الكوبون تم استخدامه من قبل'
              : '❌ هذا الكوبون منتهي الصلاحية';
          _isValidating = false;
        });
        return;
      }

      // ✨ Check minimum order for 75 EGP discount
      if (coupon.type == CouponType.discount75Fixed && widget.subtotal < 1000.0) {
        setState(() {
          _errorMessage = '❌ هذا الكوبون صالح فقط للطلبات فوق 1000 جنيه';
          _isValidating = false;
        });
        return;
      }

      // Success!
      setState(() {
        _appliedCoupon = coupon;
        _isValidating = false;
        _errorMessage = null;
      });

      widget.onCouponApplied(coupon);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تطبيق ${coupon.description} بنجاح! 🎉'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء التحقق من الكود';
        _isValidating = false;
      });
    }
  }

  void _removeCoupon() {
    setState(() {
      _appliedCoupon = null;
      _couponController.clear();
      _errorMessage = null;
    });
    widget.onCouponApplied(null);
  }

  @override
  Widget build(BuildContext context) {
    if (_appliedCoupon != null) {
      return _buildAppliedCoupon();
    }

    return _buildCouponInput();
  }

  Widget _buildCouponInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _errorMessage != null ? AppColors.error : AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_offer,
                color: AppColors.primaryAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'لديك كوبون خصم؟',
                style: AppTextStyles.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  decoration: InputDecoration(
                    hintText: 'أدخل كود الكوبون',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    errorText: _errorMessage,
                  ),
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _validateCoupon(),
                ),
              ),
              const SizedBox(width: 8),
              
              ElevatedButton(
                onPressed: _isValidating ? null : _validateCoupon,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isValidating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'تفعيل',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppliedCoupon() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.success.withOpacity(0.1),
            AppColors.success.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.success,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _appliedCoupon!.description,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'الكود: ${_appliedCoupon!.code}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          IconButton(
            onPressed: _removeCoupon,
            icon: const Icon(
              Icons.close,
              color: AppColors.error,
            ),
            tooltip: 'إزالة الكوبون',
          ),
        ],
      ),
    );
  }
}
