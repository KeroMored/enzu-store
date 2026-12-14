import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/animations/fade_slide_in.dart';
import '../../../../core/animations/staggered_grid_item.dart';
import '../../../../core/animations/motion_constants.dart';
import '../../../../core/widgets/floating_whatsapp_button.dart';
import '../../../../core/services/auth_service.dart';
import '../../../admin/presentation/cubits/admin_auth_cubit.dart';
import '../../../admin/presentation/cubits/admin_auth_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // App Bar
              _buildAppBar(context),

              // Content
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    // Hero Section
                    _buildHeroSection(context),

                    const SizedBox(height: AppSpacing.sectionSpacing),

                    // Categories
                    _buildCategoriesSection(context),

                    const SizedBox(height: AppSpacing.sectionSpacing),

                    // Featured Products (placeholder)
                    _buildFeaturedSection(context),

                    const SizedBox(height: AppSpacing.sectionSpacing),
                  ],
                ),
              ),
            ],
          ),

          // WhatsApp Floating Button
          const FloatingWhatsAppButton(
            phoneNumber: '+201201470682',
            message: 'مرحباً، أريد الاستفسار عن منتجاتكم',
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);
    final authService = context.read<AuthService>();
    
    return SliverAppBar(
      floating: true,
      backgroundColor: AppColors.surface,
      elevation: 0,
      toolbarHeight: isMobile ? 56 : 70,
      title: Row(
        children: [
          // Logo
          Image.asset(
            'assets/images/Logo.jpg',
            height: isMobile ? 35 : 45,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: AppSpacing.sm),
          if (!isMobile)
            Text(
              'متجر عبث',
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.primaryAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: AppColors.textPrimary),
          onPressed: () {},
          tooltip: 'بحث',
        ),
        IconButton(
          icon: const Icon(
            Icons.shopping_cart_outlined,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.push('/cart'),
          tooltip: 'سلة التسوق',
        ),
        // User Avatar or Login Button
        StreamBuilder(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            final user = authService.currentUser;
            
            if (user == null) {
              // Not logged in - show login button
              return IconButton(
                icon: const Icon(
                  Icons.login,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => context.push('/admin/login'),
                tooltip: 'تسجيل الدخول',
              );
            }
            
            // Logged in - show avatar with first letter
            return BlocBuilder<AdminAuthCubit, AdminAuthState>(
              builder: (context, adminState) {
                final isAdmin = adminState is AdminAuthAuthenticated;
                final firstLetter = user.email?.substring(0, 1).toUpperCase() ?? 'U';
                
                return PopupMenuButton<String>(
                  tooltip: user.email,
                  offset: const Offset(0, 50),
                  onSelected: (value) {
                    switch (value) {
                      case 'admin':
                        context.go('/admin');
                        break;
                      case 'profile':
                        context.go('/profile');
                        break;
                      case 'logout':
                        authService.signOut().then((_) {
                          if (context.mounted) {
                            context.go('/');
                          }
                        });
                        break;
                    }
                  },
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: isAdmin 
                        ? AppColors.primaryAccent 
                        : AppColors.secondaryAccent,
                    child: Text(
                      firstLetter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  itemBuilder: (context) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      enabled: false,
                      child: Row(
                        children: [
                          const Icon(Icons.email, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              user.email ?? '',
                              style: AppTextStyles.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    if (isAdmin)
                      const PopupMenuItem<String>(
                        value: 'admin',
                        child: Row(
                          children: [
                            Icon(Icons.admin_panel_settings, size: 18),
                            SizedBox(width: 8),
                            Text('لوحة التحكم'),
                          ],
                        ),
                      ),
                    const PopupMenuItem<String>(
                      value: 'profile',
                      child: Row(
                        children: [
                          Icon(Icons.person, size: 18),
                          SizedBox(width: 8),
                          Text('الملف الشخصي'),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem<String>(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, size: 18, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('تسجيل الخروج', style: TextStyle(color: AppColors.error)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    return Container(
      width: double.infinity,
      color: AppColors.surface,
      child: ResponsiveContainer(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? AppSpacing.xxl : AppSpacing.xxxl,
          ),
          child: Column(
            children: [
              // Main Heading with fade and slide up
              FadeSlideIn(
                duration: MotionConstants.durationSlow,
                begin: const Offset(0, 0.3),
                child: Text(
                  'مجموعة الخريف الجديدة',
                  style: isMobile
                      ? AppTextStyles.displaySmall
                      : AppTextStyles.displayMedium,
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Subtitle with delay
              FadeSlideIn(
                duration: MotionConstants.durationSlow,
                delay: const Duration(milliseconds: 200),
                begin: const Offset(0, 0.3),
                child: Text(
                  'اكتشف أحدث صيحات الموضة والإكسسوارات العصرية',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // CTA Button with delay
              FadeSlideIn(
                duration: MotionConstants.durationSlow,
                delay: const Duration(milliseconds: 400),
                begin: const Offset(0, 0.3),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: AnimatedContainer(
                    duration: MotionConstants.durationFast,
                    child: ElevatedButton(
                      onPressed: () => context.push('/catalog'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.md,
                        ),
                      ),
                      child: const Text('تصفح المنتجات'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context) {
    final categories = [
      {'title': 'ساعات رجالي', 'icon': Icons.watch_outlined},
      {'title': 'ساعات نسائي', 'icon': Icons.watch_outlined},
      {'title': 'حقائب', 'icon': Icons.shopping_bag_outlined},
      {'title': 'أحزمة', 'icon': Icons.checkroom_outlined},
      {'title': 'محافظ', 'icon': Icons.account_balance_wallet_outlined},
      {'title': 'عطور', 'icon': Icons.favorite_outline},
    ];

    return ResponsiveContainer(
      child: Column(
        children: [
          FadeSlideIn(
            duration: MotionConstants.durationStandard,
            begin: const Offset(0, 0.2),
            child: const SectionHeading(
              title: 'تسوق حسب الفئة',
              subtitle: 'اختر من مجموعة واسعة من المنتجات',
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildCategoryGrid(context, categories),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid(
    BuildContext context,
    List<Map<String, dynamic>> categories,
  ) {
    final columnCount = AppBreakpoints.isMobile(context)
        ? 2
        : AppBreakpoints.isTablet(context)
        ? 3
        : 4;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        childAspectRatio: 1,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return StaggeredGridItem(
          index: index,
          columnCount: columnCount,
          staggerDelay: MotionConstants.staggerShort,
          child: _buildCategoryCard(
            context,
            category['title'] as String,
            category['icon'] as IconData,
          ),
        );
      },
    );
  }

  Widget _buildCategoryCard(BuildContext context, String title, IconData icon) {
    // Map category titles to IDs
    final categoryMap = {
      'ساعات رجالي': 'watches_men',
      'ساعات نسائي': 'watches_women',
      'حقائب': 'bags',
      'أحزمة': 'belts',
      'محافظ': 'wallets',
      'عطور': 'perfumes',
    };

    return _AnimatedCategoryCard(
      title: title,
      icon: icon,
      onTap: () {
        final categoryId = categoryMap[title];
        context.push('/catalog?category=$categoryId');
      },
    );
  }

  Widget _buildFeaturedSection(BuildContext context) {
    return ResponsiveContainer(
      child: Column(
        children: [
          SectionHeading(
            title: 'المنتجات المميزة',
            action: TextButton(
              onPressed: () => context.push('/catalog'),
              child: const Text('عرض الكل'),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xxxl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: AppColors.textDisabled,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'قريباً',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'سيتم عرض المنتجات المميزة هنا',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated category card with hover effects
class _AnimatedCategoryCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _AnimatedCategoryCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_AnimatedCategoryCard> createState() => _AnimatedCategoryCardState();
}

class _AnimatedCategoryCardState extends State<_AnimatedCategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: MotionConstants.durationFast,
          curve: MotionConstants.curveEaseOutCubic,
          transform: Matrix4.identity()
            ..translate(0.0, _isHovered ? -4.0 : 0.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(
              color: _isHovered ? AppColors.primaryAccent : AppColors.border,
              width: 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.primaryAccent.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: MotionConstants.durationFast,
                transform: Matrix4.identity()..scale(_isHovered ? 1.1 : 1.0),
                child: Icon(
                  widget.icon,
                  size: 48,
                  color: AppColors.primaryAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.title,
                style: AppTextStyles.titleSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
