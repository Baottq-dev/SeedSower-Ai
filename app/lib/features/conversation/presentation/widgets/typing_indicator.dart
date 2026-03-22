import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';

/// Animated typing indicator (three bouncing dots) shown when AI is generating.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: const BoxDecoration(
          color: AppColors.aiBubble,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _AnimatedDot(controller: _controller, delayFraction: 0.0),
            _AnimatedDot(controller: _controller, delayFraction: 0.2),
            _AnimatedDot(controller: _controller, delayFraction: 0.4),
          ],
        ),
      ),
    );
  }
}

/// A single bouncing dot in the [TypingIndicator].
///
/// Each dot has its own [AnimatedBuilder] so only its own subtree rebuilds
/// on each animation frame, rather than allocating a new [List] + 9 widgets
/// inside a shared [AnimatedBuilder.builder].
class _AnimatedDot extends StatelessWidget {
  const _AnimatedDot({
    required this.controller,
    required this.delayFraction,
  });

  final AnimationController controller;
  final double delayFraction;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = (controller.value - delayFraction).clamp(0.0, 1.0);
        final bounce = t < 0.5 ? t * 2 : 2 - t * 2;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Transform.translate(
            offset: Offset(0, -4 * bounce),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withValues(
                  alpha: 0.4 + 0.6 * bounce,
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}
