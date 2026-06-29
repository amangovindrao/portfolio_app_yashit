/// Type-safe references to bundled assets. Prevents fragile string paths.
abstract final class AssetPaths {
  AssetPaths._();

  static const String _images = 'assets/images';
  static const String _icons = 'assets/icons';
  static const String _svg = 'assets/svg';
  static const String _lottie = 'assets/lottie';
  static const String _animations = 'assets/animations';

  // Brand
  static const String logo = '$_images/logo.png';
  static const String logoMark = '$_svg/logo_mark.svg';

  // Placeholders
  static const String avatarPlaceholder = '$_images/avatar_placeholder.png';
  static const String imagePlaceholder = '$_images/image_placeholder.png';

  // Animations
  static const String splashAnimation = '$_lottie/splash.json';
  static const String emptyState = '$_lottie/empty_state.json';
  static const String loadingAnimation = '$_animations/loading.json';

  // Icon helper
  static String icon(String name) => '$_icons/$name';
}
