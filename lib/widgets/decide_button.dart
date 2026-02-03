import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DecideButton extends StatefulWidget {
  final bool enabled;
  final bool isDeciding;
  final VoidCallback onPressed;

  const DecideButton({
    super.key,
    required this.enabled,
    required this.isDeciding,
    required this.onPressed,
  });

  @override
  State<DecideButton> createState() => _DecideButtonState();
}

class _DecideButtonState extends State<DecideButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.enabled && !widget.isDeciding) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(DecideButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !widget.isDeciding) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handlePress() {
    HapticFeedback.heavyImpact();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.enabled && !widget.isDeciding ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: widget.enabled
              ? [
                  BoxShadow(
                    color: Colors.orange.withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          onPressed: widget.enabled && !widget.isDeciding ? _handlePress : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.enabled ? Colors.orange : Colors.grey.shade300,
            foregroundColor: Colors.white,
            padding: const EdgeInsetsDirectional.all(40),
            shape: const CircleBorder(),
            elevation: widget.enabled ? 8 : 2,
          ),
          child: widget.isDeciding
              ? const SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    color: Colors.white,
                  ),
                )
              : const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.restaurant, size: 40),
                    SizedBox(height: 8),
                    Text(
                      '决策！',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
