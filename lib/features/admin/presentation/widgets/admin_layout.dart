import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../cubits/admin_auth_cubit.dart';

class AdminLayout extends StatefulWidget {
  final Widget child;
  final String title;

  const AdminLayout({super.key, required this.child, required this.title});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  bool _sidebarExpanded = true;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    if (isMobile) {
      return _buildMobileLayout();
    } else {
      return _buildDesktopLayout();
    }
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(widget.title, style: AppTextStyles.titleLarge),
        actions: [_buildUserMenu()],
      ),
      drawer: _buildDrawer(),
      body: widget.child,
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),

          // Main Content
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: _sidebarExpanded ? 250 : 70,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          // Logo/Header
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.storefront,
                  color: AppColors.primaryAccent,
                  size: _sidebarExpanded ? 32 : 28,
                ),
                if (_sidebarExpanded) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'لوحة التحكم',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.primaryAccent,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              children: [
                _buildNavItem(
                  icon: Icons.dashboard_outlined,
                  label: 'الرئيسية',
                  route: '/admin',
                ),
                _buildNavItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'المنتجات',
                  route: '/admin/products',
                ),
                _buildNavItem(
                  icon: Icons.shopping_bag_outlined,
                  label: 'الطلبات',
                  route: '/admin/orders',
                ),
                _buildNavItem(
                  icon: Icons.analytics_outlined,
                  label: 'الإحصائيات',
                  route: '/admin/analytics',
                ),
                _buildNavItem(
                  icon: Icons.people_outline,
                  label: 'الموردين',
                  route: '/admin/suppliers',
                ),
                _buildNavItem(
                  icon: Icons.analytics_outlined,
                  label: 'التقارير',
                  route: '/admin/reports',
                ),
                _buildNavItem(
                  icon: Icons.local_shipping_outlined,
                  label: 'إعدادات الشحن',
                  route: '/admin/shipping',
                ),
                _buildNavItem(
                  icon: Icons.settings_outlined,
                  label: 'الإعدادات',
                  route: '/admin/settings',
                ),
              ],
            ),
          ),

          // Toggle Button
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  _sidebarExpanded = !_sidebarExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  mainAxisAlignment: _sidebarExpanded
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.center,
                  children: [
                    Icon(
                      _sidebarExpanded
                          ? Icons.chevron_left
                          : Icons.chevron_right,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: Column(
        children: [
          // Header
          Container(
            height: 150,
            color: AppColors.primaryAccent,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.storefront,
                  color: AppColors.textInverse,
                  size: 48,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'لوحة التحكم',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.textInverse,
                  ),
                ),
              ],
            ),
          ),

          // Navigation
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'الرئيسية',
                  route: '/admin',
                ),
                _buildDrawerItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'المنتجات',
                  route: '/admin/products',
                ),
                _buildDrawerItem(
                  icon: Icons.shopping_bag_outlined,
                  label: 'الطلبات',
                  route: '/admin/orders',
                ),
                _buildDrawerItem(
                  icon: Icons.analytics_outlined,
                  label: 'الإحصائيات',
                  route: '/admin/analytics',
                ),
                _buildDrawerItem(
                  icon: Icons.people_outline,
                  label: 'الموردين',
                  route: '/admin/suppliers',
                ),
                _buildDrawerItem(
                  icon: Icons.analytics_outlined,
                  label: 'التقارير',
                  route: '/admin/reports',
                ),
                _buildDrawerItem(
                  icon: Icons.local_shipping_outlined,
                  label: 'إعدادات الشحن',
                  route: '/admin/shipping',
                ),
                _buildDrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'الإعدادات',
                  route: '/admin/settings',
                ),
              ],
            ),
          ),

          // Logout
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text('تسجيل الخروج'),
              onTap: () {
                context.read<AdminAuthCubit>().signOut();
                context.go('/admin/login');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(widget.title, style: AppTextStyles.headlineSmall),
          ),
          _buildUserMenu(),
        ],
      ),
    );
  }

  Widget _buildUserMenu() {
    final admin = context.read<AdminAuthCubit>().currentAdmin;

    return PopupMenuButton(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryLight,
            child: Text(
              admin?.displayName.substring(0, 1).toUpperCase() ?? 'A',
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.primaryAccent,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.arrow_drop_down, size: 20),
        ],
      ),
      itemBuilder: (context) => <PopupMenuEntry>[
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                admin?.displayName ?? 'مسؤول',
                style: AppTextStyles.titleSmall,
              ),
              Text(
                admin?.email ?? '',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 20),
              SizedBox(width: AppSpacing.sm),
              Text('الملف الشخصي'),
            ],
          ),
          onTap: () {},
        ),
        PopupMenuItem(
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 20),
              SizedBox(width: AppSpacing.sm),
              Text('الإعدادات'),
            ],
          ),
          onTap: () => context.push('/admin/settings'),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: AppColors.error),
              SizedBox(width: AppSpacing.sm),
              Text('تسجيل الخروج', style: TextStyle(color: AppColors.error)),
            ],
          ),
          onTap: () {
            context.read<AdminAuthCubit>().signOut();
            context.go('/admin/login');
          },
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required String route,
  }) {
    final currentRoute = GoRouterState.of(context).uri.path;
    final isActive = currentRoute == route;

    return InkWell(
      onTap: () => context.go(route),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: _sidebarExpanded ? AppSpacing.md : AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryLight : Colors.transparent,
          border: isActive
              ? Border(
                  right: BorderSide(color: AppColors.primaryAccent, width: 3),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive
                  ? AppColors.primaryAccent
                  : AppColors.textSecondary,
              size: 24,
            ),
            if (_sidebarExpanded) ...[
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isActive
                        ? AppColors.primaryAccent
                        : AppColors.textPrimary,
                    fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required String route,
  }) {
    final currentRoute = GoRouterState.of(context).uri.path;
    final isActive = currentRoute == route;

    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppColors.primaryAccent : AppColors.textSecondary,
      ),
      title: Text(
        label,
        style: AppTextStyles.bodyMedium.copyWith(
          color: isActive ? AppColors.primaryAccent : AppColors.textPrimary,
          fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
        ),
      ),
      selected: isActive,
      selectedTileColor: AppColors.primaryLight,
      onTap: () {
        Navigator.pop(context); // Close drawer
        context.go(route);
      },
    );
  }
}
