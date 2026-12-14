import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/theme/app_spacing.dart';
import '../animations/motion_constants.dart';

/// Premium floating WhatsApp contact button with smooth animations
class FloatingWhatsAppButton extends StatefulWidget {
  final String phoneNumber;
  final String? message;
  final bool showTooltip;
  final String tooltipText;

  const FloatingWhatsAppButton({
    super.key,
    required this.phoneNumber,
    this.message,
    this.showTooltip = true,
    this.tooltipText = 'تواصل معنا',
  });

  @override
  State<FloatingWhatsAppButton> createState() => _FloatingWhatsAppButtonState();
}

class _FloatingWhatsAppButtonState extends State<FloatingWhatsAppButton>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late AnimationController _entranceController;
  late Animation<double> _floatAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _entranceOpacity;
  late Animation<double> _entranceScale;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    // Entrance animation
    _entranceController = AnimationController(
      duration: MotionConstants.durationSlow,
      vsync: this,
    );

    _entranceOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: MotionConstants.curveEaseOutCubic,
      ),
    );

    _entranceScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: MotionConstants.curveEaseOutBack,
      ),
    );

    // Float animation
    _floatController = AnimationController(
      duration: MotionConstants.floatCycleDuration,
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation =
        Tween<double>(begin: 0.0, end: MotionConstants.floatAmplitude).animate(
          CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
        );

    // Pulse animation
    _pulseController = AnimationController(
      duration: MotionConstants.pulseDuration,
      vsync: this,
    );

    _pulseAnimation =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween<double>(begin: 1.0, end: MotionConstants.pulseScale),
            weight: 50,
          ),
          TweenSequenceItem(
            tween: Tween<double>(begin: MotionConstants.pulseScale, end: 1.0),
            weight: 50,
          ),
        ]).animate(
          CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
        );

    // Start entrance
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _entranceController.forward();
      }
    });

    // Periodic pulse
    _startPeriodicPulse();
  }

  void _startPeriodicPulse() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _pulseController.forward().then((_) {
          if (mounted) {
            _pulseController.reset();
            _startPeriodicPulse();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    final encodedMessage = widget.message != null
        ? Uri.encodeComponent(widget.message!)
        : '';
    final url = Uri.parse(
      'https://wa.me/${widget.phoneNumber}${encodedMessage.isNotEmpty ? '?text=$encodedMessage' : ''}',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: AppSpacing.xl,
      left: AppSpacing.xl, // RTL: left for Arabic
      child: SafeArea(
        child: FadeTransition(
          opacity: _entranceOpacity,
          child: ScaleTransition(
            scale: _entranceScale,
            child: AnimatedBuilder(
              animation: _floatAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, -_floatAnimation.value),
                  child: child,
                );
              },
              child: ScaleTransition(
                scale: _pulseAnimation,
                child: MouseRegion(
                  onEnter: (_) => setState(() => _isHovered = true),
                  onExit: (_) => setState(() => _isHovered = false),
                  child: Tooltip(
                    message: widget.showTooltip ? widget.tooltipText : '',
                    child: Material(
                      elevation: _isHovered ? 12 : 8,
                      shadowColor: const Color(0xFF25D366).withOpacity(0.3),
                      shape: const CircleBorder(),
                      color: const Color(0xFF25D366), // WhatsApp green
                      child: InkWell(
                        onTap: _openWhatsApp,
                        customBorder: const CircleBorder(),
                        child: AnimatedContainer(
                          duration: MotionConstants.durationFast,
                          width: 60,
                          height: 60,
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(
                            'assets/icons/WhatsApp.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              // Fallback to simple icon if image not found
                              return const Icon(
                                Icons.chat,
                                color: Colors.white,
                                size: 32,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
