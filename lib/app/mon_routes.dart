/// Stable entry points for the development preview.
/// Protected content routes and deep links must be added behind auth in M02+.
abstract final class MonRoutes {
  static const shell = '/';
  static const camera = '/camera';
  static const settings = '/settings';
}

enum MonTab { home, circles, memories, profile }
