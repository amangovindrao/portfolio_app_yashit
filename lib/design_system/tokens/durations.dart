/// Animation duration tokens. Keep motion quick and consistent.
abstract final class Motion {
  Motion._();

  static const Duration instant = Duration(milliseconds: 80);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration moderate = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration page = Duration(milliseconds: 400);
}
