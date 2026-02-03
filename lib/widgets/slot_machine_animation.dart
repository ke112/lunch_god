import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SlotMachineAnimation extends StatefulWidget {
  final List<String> items;
  final String finalResult;
  final VoidCallback onComplete;

  const SlotMachineAnimation({
    super.key,
    required this.items,
    required this.finalResult,
    required this.onComplete,
  });

  @override
  State<SlotMachineAnimation> createState() => _SlotMachineAnimationState();
}

class _SlotMachineAnimationState extends State<SlotMachineAnimation> {
  String _currentDisplay = '';
  Timer? _timer;
  int _iteration = 0;
  final Random _random = Random();

  // Animation parameters
  static const int totalDuration = 3000; // 3 seconds total
  static const int minInterval = 50; // fastest interval
  static const int maxInterval = 400; // slowest interval before final

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  void _startAnimation() {
    if (widget.items.isEmpty) {
      _currentDisplay = widget.finalResult;
      widget.onComplete();
      return;
    }

    _currentDisplay = widget.items[_random.nextInt(widget.items.length)];
    _scheduleNext(minInterval);
  }

  void _scheduleNext(int currentInterval) {
    _timer?.cancel();

    final elapsed = _iteration * currentInterval;
    if (elapsed >= totalDuration) {
      // Final stop on the result
      setState(() {
        _currentDisplay = widget.finalResult;
      });
      HapticFeedback.heavyImpact();
      widget.onComplete();
      return;
    }

    _timer = Timer(Duration(milliseconds: currentInterval), () {
      setState(() {
        // Pick a random item, but try to avoid the same one twice in a row
        String next;
        do {
          next = widget.items[_random.nextInt(widget.items.length)];
        } while (next == _currentDisplay && widget.items.length > 1);
        _currentDisplay = next;
      });

      // Light haptic feedback for each tick
      HapticFeedback.selectionClick();

      _iteration++;

      // Calculate next interval (slowing down exponentially)
      final progress = elapsed / totalDuration;
      final nextInterval = (minInterval + (maxInterval - minInterval) * pow(progress, 2)).toInt();
      _scheduleNext(nextInterval);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 80),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        _currentDisplay,
        key: ValueKey(_currentDisplay + _iteration.toString()),
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: Colors.orange.shade800,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
