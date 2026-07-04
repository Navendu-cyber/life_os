import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Extra design tokens that don't fit Material's ThemeData directly —
/// card shadow recipe, subtle glass overlay, and semantic colors
/// (success/warning/danger/info) that stay consistent across modes.
@immutable
class LifeOSThemeExtension extends ThemeExtension<LifeOSThemeExtension> {
  final List<BoxShadow> cardShadow;
  final Color cardBorder;
  final Color glassOverlay;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  const LifeOSThemeExtension({
    required this.cardShadow,
    required this.cardBorder,
    required this.glassOverlay,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  static const light = LifeOSThemeExtension(
    cardShadow: [
      BoxShadow(
        color: Color(0x14000000),
        blurRadius: 16,
        offset: Offset(0, 4),
      ),
    ],
    cardBorder: AppColors.lightBorder,
    glassOverlay: Color(0x99FFFFFF),
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    info: AppColors.info,
  );

  static const dark = LifeOSThemeExtension(
    // Dark mode leans on a hairline border instead of a heavy shadow —
    // shadows barely read against a near-black background.
    cardShadow: [
      BoxShadow(
        color: Color(0x40000000),
        blurRadius: 12,
        offset: Offset(0, 2),
      ),
    ],
    cardBorder: AppColors.darkBorder,
    glassOverlay: Color(0x992D333B),
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    info: AppColors.info,
  );

  @override
  LifeOSThemeExtension copyWith({
    List<BoxShadow>? cardShadow,
    Color? cardBorder,
    Color? glassOverlay,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
  }) {
    return LifeOSThemeExtension(
      cardShadow: cardShadow ?? this.cardShadow,
      cardBorder: cardBorder ?? this.cardBorder,
      glassOverlay: glassOverlay ?? this.glassOverlay,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
    );
  }

  @override
  LifeOSThemeExtension lerp(ThemeExtension<LifeOSThemeExtension>? other, double t) {
    if (other is! LifeOSThemeExtension) return this;
    return LifeOSThemeExtension(
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      glassOverlay: Color.lerp(glassOverlay, other.glassOverlay, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
