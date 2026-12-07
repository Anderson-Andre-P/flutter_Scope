/// Every route path of the app, in one place.
abstract final class AppRoutes {
  static const apps = '/apps';
  static const insights = '/insights';
  static const settings = '/settings';

  /// Outside the shell: scanning and details have no bottom navigation.
  static const scan = '/scan';
  static const appDetail = '/app/:id';
  static String appDetailOf(String id) => '/app/${Uri.encodeComponent(id)}';
}
