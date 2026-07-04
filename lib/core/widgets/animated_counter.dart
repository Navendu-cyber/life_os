import 'package:flutter/material.dart';
import '../constants/app_durations.dart';

/// Animates a number counting up/down to [value] whenever it changes.
/// Used for streak counts, expense totals, task completion counts, etc.
/// [formatter] lets callers render currency, percentages, or plain ints.
class AnimatedCounter extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final String Function(double) formatter;
  final Duration duration;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.formatter = _defaultFormatter,
    this.duration = AppDurations.slow,
  });

  static String _defaultFormatter(double v) => v.round().toString();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: AppDurations.emphasized,
      builder: (context, animatedValue, _) {
        return Text(formatter(animatedValue), style: style);
      },
    );
  }
}
