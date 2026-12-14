import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../animations/motion_constants.dart';

/// Animated cart icon with badge showing item count
/// Features bounce animation when count changes
class AnimatedCartBadge extends StatefulWidget {
  final int itemCount;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? badgeColor;
  final double iconSize;

  const AnimatedCartBadge({
    super.key,
    required this.itemCount,
    required this.onTap,
    this.iconColor,
    this.badgeColor,
    this.iconSize = 24.0,
  });

  @override
  State<AnimatedCartBadge> createState() => _AnimatedCartBadgeState();
}

class _AnimatedCartBadgeState extends State<AnimatedCartBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  int _previousCount = 0;

  @override
  void initState() {
    super.initState();
    _previousCount = widget.itemCount;

    _bounceController = AnimationController(
      vsync: this,
      duration: MotionConstants.durationFast,
    );

    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.3,
        ).chain(CurveTween(curve: MotionConstants.curveEaseOutBack)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.3,
          end: 1.0,
        ).chain(CurveTween(curve: MotionConstants.curveEaseOutCubic)),
        weight: 50,
      ),
    ]).animate(_bounceController);
  }

  @override
  void didUpdateWidget(AnimatedCartBadge oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Trigger bounce animation when count increases
    if (widget.itemCount > _previousCount) {
      _bounceController.forward(from: 0.0);
    }

    _previousCount = widget.itemCount;
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          return Transform.scale(scale: _bounceAnimation.value, child: child);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              color: widget.iconColor ?? AppColors.textPrimary,
              size: widget.iconSize,
            ),
            if (widget.itemCount > 0)
              Positioned(
                right: -6,
                top: -6,
                child: AnimatedContainer(
                  duration: MotionConstants.durationFast,
                  curve: MotionConstants.curveEaseOutCubic,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  decoration: BoxDecoration(
                    color: widget.badgeColor ?? AppColors.primaryAccent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      widget.itemCount > 99
                          ? '99+'
                          : widget.itemCount.toString(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textInverse,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      onPressed: widget.onTap,
      tooltip: 'سلة التسوق',
    );
  }
}
