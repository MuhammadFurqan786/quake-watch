/// Route names in one place, so a path typo is a compile error somewhere
/// obvious rather than a blank screen at runtime.
abstract final class AppRoutes {
  static const String list = '/';
  static const String detail = '/quake/:id';

  static String detailPath(String id) => '/quake/$id';
}
