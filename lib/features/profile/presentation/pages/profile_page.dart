import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/services/auth_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final user = authService.currentUser;

    if (user == null) {
      // Not logged in, redirect to login
      Future.microtask(() => context.go('/admin/login'));
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xl),

                // Avatar
                CircleAvatar(
                  radius: 60,
                  backgroundColor: AppColors.secondaryAccent,
                  child: Text(
                    user.email?.substring(0, 1).toUpperCase() ?? 'U',
                    style: AppTextStyles.displayMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Name
                if (user.displayName != null)
                  Text(
                    user.displayName!,
                    style: AppTextStyles.titleLarge,
                    textAlign: TextAlign.center,
                  ),

                const SizedBox(height: AppSpacing.xs),

                // Email
                Text(
                  user.email ?? '',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: AppSpacing.xxl),

                // Info Card
                Card(
                  elevation: 0,
                  color: AppColors.surface,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'معلومات الحساب',
                          style: AppTextStyles.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        _buildInfoRow(
                          icon: Icons.email,
                          label: 'البريد الإلكتروني',
                          value: user.email ?? '-',
                        ),

                        const Divider(height: AppSpacing.lg),

                        _buildInfoRow(
                          icon: Icons.verified_user,
                          label: 'التحقق',
                          value: user.emailVerified ? 'تم التحقق' : 'لم يتم التحقق',
                          valueColor: user.emailVerified
                              ? AppColors.success
                              : AppColors.warning,
                        ),

                        const Divider(height: AppSpacing.lg),

                        _buildInfoRow(
                          icon: Icons.access_time,
                          label: 'تاريخ الإنشاء',
                          value: user.metadata.creationTime != null
                              ? _formatDate(user.metadata.creationTime!)
                              : '-',
                        ),

                        const Divider(height: AppSpacing.lg),

                        _buildInfoRow(
                          icon: Icons.login,
                          label: 'آخر تسجيل دخول',
                          value: user.metadata.lastSignInTime != null
                              ? _formatDate(user.metadata.lastSignInTime!)
                              : '-',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Actions
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('تسجيل الخروج'),
                          content: const Text(
                            'هل أنت متأكد من تسجيل الخروج؟',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('إلغاء'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                              ),
                              child: const Text('تسجيل الخروج'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true && context.mounted) {
                        await authService.signOut();
                        if (context.mounted) {
                          context.go('/');
                        }
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('تسجيل الخروج'),
                  ),
                ),

                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
