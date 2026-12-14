import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../../../../core/widgets/responsive_container.dart';

class OrderConfirmationPage extends StatefulWidget {
  final String orderId;

  const OrderConfirmationPage({super.key, required this.orderId});

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    try {
      // Get order repository from context
      // For now, we'll create a dummy order
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('تأكيد الطلب', style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAccent),
            )
          : _error != null
          ? _buildError()
          : _buildConfirmation(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: AppColors.error),
            const SizedBox(height: AppSpacing.lg),
            Text('حدث خطأ', style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('العودة للرئيسية'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmation() {
    final isMobile = AppBreakpoints.isMobile(context);

    return ResponsiveContainer(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? AppSpacing.md : AppSpacing.xl),
        child: Column(
          children: [
            // Success Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 80,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Success Message
            Text(
              'تم استلام طلبك بنجاح!',
              style: AppTextStyles.displaySmall.copyWith(
                color: AppColors.success,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'شكراً لك! سنتواصل معك قريباً لتأكيد الطلب',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Order Details Card
            Container(
              width: isMobile ? double.infinity : 600,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تفاصيل الطلب', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: AppSpacing.lg),

                  // Order Number (mock)
                  _buildDetailRow(
                    'رقم الطلب',
                    'ORD-20260126-ABCD',
                    isHighlighted: true,
                    canCopy: true,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Tracking Token (mock)
                  _buildDetailRow(
                    'رمز التتبع',
                    'xxxx-xxxx-xxxx',
                    subtitle: 'استخدم هذا الرمز مع رقم الهاتف لتتبع طلبك',
                    canCopy: true,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  _buildDetailRow('حالة الطلب', 'قيد الانتظار'),
                  const SizedBox(height: AppSpacing.md),

                  _buildDetailRow('طريقة الدفع', 'الدفع عند الاستلام'),
                  const SizedBox(height: AppSpacing.md),

                  _buildDetailRow(
                    'المجموع الكلي',
                    'XXX.XX ج.م',
                    isHighlighted: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Info Card
            Container(
              width: isMobile ? double.infinity : 600,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                border: Border.all(color: AppColors.info),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.info),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'سيتم التواصل معك خلال 24 ساعة لتأكيد الطلب وموعد التوصيل',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Action Buttons
            if (isMobile) ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('العودة للرئيسية'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/track-order'),
                  icon: const Icon(Icons.search),
                  label: const Text('تتبع الطلب'),
                ),
              ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('العودة للرئيسية'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  SizedBox(
                    width: 200,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/track-order'),
                      icon: const Icon(Icons.search),
                      label: const Text('تتبع الطلب'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    String? subtitle,
    bool isHighlighted = false,
    bool canCopy = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Row(
              children: [
                Text(
                  value,
                  style: isHighlighted
                      ? AppTextStyles.titleMedium.copyWith(
                          color: AppColors.primaryAccent,
                        )
                      : AppTextStyles.bodyMedium,
                ),
                if (canCopy) ...[
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: value));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم النسخ'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    color: AppColors.textSecondary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ],
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textDisabled,
            ),
          ),
        ],
      ],
    );
  }
}
