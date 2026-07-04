import 'package:flutter/material.dart';
import '../theme/theme_extensions.dart';

/// Shorthand accessors so widgets read `context.colors.primary` /
/// `context.textTheme.titleLarge` / `context.lifeos.cardShadow` instead of
/// the full `Theme.of(context)...` chain everywhere.
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  LifeOSThemeExtension get lifeos =>
      Theme.of(this).extension<LifeOSThemeExtension>()!;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Size get screenSize => MediaQuery.sizeOf(this);

  bool get isCompact => screenSize.width < 600;

  EdgeInsets get safePadding => MediaQuery.paddingOf(this);
}
