/// Consistent spacing scale used across the whole app.
///
/// Keeping every screen on this scale (instead of ad-hoc numbers) is most of
/// what makes a UI feel "Apple-like" / intentional rather than generic.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;

  /// Standard screen horizontal padding.
  static const double screenPadding = 20;

  /// Standard card corner radius.
  static const double cardRadius = 18;

  /// Small chip / tag corner radius.
  static const double chipRadius = 10;

  /// Bottom nav bar height (excluding safe area).
  static const double bottomNavHeight = 64;
}
