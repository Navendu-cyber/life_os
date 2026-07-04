import 'package:flutter/material.dart';

/// LifeOS color system.
///
/// Dark mode leans on a GitHub-dark-inspired neutral scale so long dashboard
/// sessions stay easy on the eyes. Light mode uses a warm off-white instead
/// of stark white to keep the "premium, not clinical" feel from the brief.
/// One accent color is used sparingly for primary actions and highlights;
/// category colors are a separate fixed palette so charts stay legible.
class AppColors {
  AppColors._();

  // ---- Brand / accent ----
  static const Color accent = Color(0xFF6C8CFF); // soft indigo-blue
  static const Color accentDark = Color(0xFF7C9CFF);

  // ---- Dark theme neutrals (GitHub-dark inspired) ----
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkSurfaceElevated = Color(0xFF1C2129);
  static const Color darkBorder = Color(0xFF30363D);
  static const Color darkTextPrimary = Color(0xFFE6EDF3);
  static const Color darkTextSecondary = Color(0xFF8B949E);

  // ---- Light theme neutrals ----
  static const Color lightBackground = Color(0xFFFAF9F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE8E6E1);
  static const Color lightTextPrimary = Color(0xFF1A1D21);
  static const Color lightTextSecondary = Color(0xFF6B7280);

  // ---- Semantic ----
  static const Color success = Color(0xFF3FB950);
  static const Color warning = Color(0xFFD29922);
  static const Color danger = Color(0xFFF85149);
  static const Color info = Color(0xFF58A6FF);

  // ---- Fixed task-category palette (9 categories) ----
  static const Map<String, Color> taskCategoryColors = {
    'work': Color(0xFF58A6FF),
    'flutter': Color(0xFF6C8CFF),
    'bca': Color(0xFFBC8CFF),
    'embeddedSystems': Color(0xFF39C5CF),
    'workout': Color(0xFFF778BA),
    'cooking': Color(0xFFDB9A3C),
    'laundry': Color(0xFF56D364),
    'contentCreation': Color(0xFFE3B341),
    'reading': Color(0xFF79C0FF),
  };

  // ---- Fixed expense-category palette (12 categories) ----
  static const Map<String, Color> expenseCategoryColors = {
    'food': Color(0xFFF0883E),
    'travel': Color(0xFF58A6FF),
    'shopping': Color(0xFFDB61A2),
    'health': Color(0xFF3FB950),
    'subscriptions': Color(0xFFBC8CFF),
    'family': Color(0xFFE3B341),
    'friends': Color(0xFF79C0FF),
    'electronics': Color(0xFF6E7681),
    'education': Color(0xFF39C5CF),
    'entertainment': Color(0xFFF778BA),
    'bills': Color(0xFFF85149),
    'other': Color(0xFF8B949E),
  };
}
