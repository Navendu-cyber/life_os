import 'package:flutter/material.dart';
import '../constants/app_durations.dart';
import '../constants/app_spacing.dart';
import '../extensions/context_extensions.dart';

/// The base card used everywhere in LifeOS — rounded corners, hairline
/// border in dark mode / soft shadow in light mode, and an optional tap
/// ripple with a gentle scale-down press animation so the UI feels tactile
/// without being showy.
class PremiumCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.backgroundColor,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.cardRadius);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: AppDurations.fast,
      curve: AppDurations.standard,
      child: Material(
        color: widget.backgroundColor ?? context.colors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: context.lifeos.cardBorder, width: 1),
              boxShadow: context.isDark ? null : context.lifeos.cardShadow,
            ),
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
