import 'package:flutter/material.dart';
import 'motion_constants.dart';

/// Wrapper for grid items with staggered entrance animations
class StaggeredGridItem extends StatefulWidget {
  final Widget child;
  final int index;
  final int columnCount;
  final Duration staggerDelay;
  final Duration duration;
  final bool animate;

  const StaggeredGridItem({
    super.key,
    required this.child,
    required this.index,
    this.columnCount = 1,
    this.staggerDelay = MotionConstants.staggerMedium,
    this.duration = MotionConstants.durationStandard,
    this.animate = true,
  });

  @override
  State<StaggeredGridItem> createState() => _StaggeredGridItemState();
}

class _StaggeredGridItemState extends State<StaggeredGridItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: MotionConstants.curveEaseOutCubic,
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: MotionConstants.curveEaseOutCubic,
          ),
        );

    if (widget.animate) {
      // Calculate row-based delay for more natural stagger
      final row = widget.index ~/ widget.columnCount;
      final delayMs = widget.staggerDelay.inMilliseconds * row;
      final cappedDelay = delayMs.clamp(0, 600); // Cap at 600ms

      Future.delayed(Duration(milliseconds: cappedDelay), () {
        if (mounted) {
          _controller.forward();
        }
      });
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) {
      return widget.child;
    }

    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}
