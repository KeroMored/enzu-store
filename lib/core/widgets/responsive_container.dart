import 'package:flutter/material.dart';
import '../../app/theme/app_breakpoints.dart';
import '../../app/theme/app_spacing.dart';

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final bool centerContent;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.centerContent = true,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = AppBreakpoints.getMaxContentWidth(context);
    final horizontalPadding = _getHorizontalPadding(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: centerContent
          ? Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            )
          : child,
    );
  }

  double _getHorizontalPadding(BuildContext context) {
    if (AppBreakpoints.isMobile(context)) {
      return AppSpacing.pagePaddingMobile;
    } else if (AppBreakpoints.isTablet(context)) {
      return AppSpacing.pagePaddingTablet;
    } else {
      return AppSpacing.pagePaddingDesktop;
    }
  }
}
