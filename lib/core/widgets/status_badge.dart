import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../app/theme/app_spacing.dart';

enum BadgeType {
  sale,
  newArrival,
  outOfStock,
  orderPending,
  orderProcessing,
  orderShipped,
  orderDelivered,
  orderCancelled,
  success,
  error,
  warning,
  info,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final bool outlined;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.outlined = false,
  });

  // Named constructors
  const StatusBadge.sale({super.key, String? label})
    : label = label ?? 'تخفيض',
      type = BadgeType.sale,
      outlined = false;

  const StatusBadge.featured({super.key})
    : label = 'مميز',
      type = BadgeType.newArrival,
      outlined = false;

  const StatusBadge.outOfStock({super.key})
    : label = 'غير متوفر',
      type = BadgeType.outOfStock,
      outlined = false;

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: outlined ? colors.background : colors.foreground,
        border: outlined
            ? Border.all(color: colors.foreground, width: 1)
            : null,
      ),
      child: Text(
        label,
        style: AppTextStyles.badge.copyWith(
          color: outlined ? colors.foreground : colors.textColor,
        ),
      ),
    );
  }

  _BadgeColors _getColors() {
    switch (type) {
      case BadgeType.sale:
        return _BadgeColors(
          background: AppColors.saleLight,
          foreground: AppColors.sale,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.newArrival:
        return _BadgeColors(
          background: AppColors.newBadgeLight,
          foreground: AppColors.newBadge,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.outOfStock:
        return _BadgeColors(
          background: AppColors.outOfStockLight,
          foreground: AppColors.outOfStock,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.orderPending:
        return _BadgeColors(
          background: AppColors.orderPendingLight,
          foreground: AppColors.orderPending,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.orderProcessing:
        return _BadgeColors(
          background: AppColors.orderProcessingLight,
          foreground: AppColors.orderProcessing,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.orderShipped:
        return _BadgeColors(
          background: AppColors.orderShippedLight,
          foreground: AppColors.orderShipped,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.orderDelivered:
        return _BadgeColors(
          background: AppColors.orderDeliveredLight,
          foreground: AppColors.orderDelivered,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.orderCancelled:
        return _BadgeColors(
          background: AppColors.orderCancelledLight,
          foreground: AppColors.orderCancelled,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.success:
        return _BadgeColors(
          background: AppColors.successLight,
          foreground: AppColors.success,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.error:
        return _BadgeColors(
          background: AppColors.errorLight,
          foreground: AppColors.error,
          textColor: AppColors.textOnDark,
        );
      case BadgeType.warning:
        return _BadgeColors(
          background: AppColors.warningLight,
          foreground: AppColors.warning,
          textColor: AppColors.textPrimary,
        );
      case BadgeType.info:
        return _BadgeColors(
          background: AppColors.infoLight,
          foreground: AppColors.info,
          textColor: AppColors.textOnDark,
        );
    }
  }
}

class _BadgeColors {
  final Color background;
  final Color foreground;
  final Color textColor;

  _BadgeColors({
    required this.background,
    required this.foreground,
    required this.textColor,
  });
}
