/// Central registry of route paths, kept as constants so screens never
/// hand-type a path string that could drift from app_router.dart.
class RouteNames {
  RouteNames._();

  static const dashboard = '/dashboard';

  static const tasks = '/tasks';
  static const taskCalendar = '/tasks/calendar';
  static const taskStats = '/tasks/stats/:category';

  static const expenses = '/expenses';
  static const addExpense = '/expenses/add';
  static const editExpense = '/expenses/edit/:id';
  static const expenseDetail = '/expenses/detail/:id';
  static const expenseStats = '/expenses/stats';
  static const expenseCalendar = '/expenses/calendar';
  static const receiptViewer = '/expenses/receipt/:id';

  static const profile = '/profile';
  static const backup = '/profile/backup';
  static const about = '/profile/about';
}
