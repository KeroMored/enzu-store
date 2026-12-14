import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../widgets/admin_layout.dart';

class AdminSuppliersPage extends StatelessWidget {
  const AdminSuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'إدارة الموردين',
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Coming Soon Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 80,
                    color: AppColors.textSecondary.withOpacity(0.3),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'إدارة الموردين',
                    style: AppTextStyles.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'هذه الميزة قيد التطوير',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'الميزات القادمة:',
                    style: AppTextStyles.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildFeatureItem('إضافة وإدارة معلومات الموردين'),
                  _buildFeatureItem('تتبع المشتريات من كل مورد'),
                  _buildFeatureItem('تقييم أداء الموردين'),
                  _buildFeatureItem('إدارة العقود والاتفاقيات'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, size: 20, color: AppColors.success),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
        ],
      ),
    );
  }
}
