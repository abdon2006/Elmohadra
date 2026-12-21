abstract class AppAssets {
  static const String logo = 'assets/images/Logo_without_bg.svg';
  static const String logoPng = 'assets/images/Logo_without_bg.png';

  /// Full-screen background, one per brightness. Drawn once behind every route
  /// by AppBackground, so a screen never carries its own copy.
  static const String backgroundDark = 'assets/images/bg_dark.png';
  static const String backgroundLight = 'assets/images/bg_light.png';
  static const String finalChapterCard = 'assets/images/monster.webp';
  static const String normalChapterCard = 'assets/images/book.webp';

  /// ===================== events ==============================
  static const String boosEvent = 'assets/images/boss_event.webp';
  static const String pvpEvent = 'assets/images/pvp_event.webp';
  static const String storeEvent = 'assets/images/store_event.jpg';

  /// ===================== sounds ==============================
  static const String countdown = 'sound/countdown.ogg';
  static const String lose = 'sound/lose.ogg';
  static const String victory = 'sound/victory.ogg';
  static const String rightAnswer = 'sound/right_answer.ogg';
  static const String wrongAnswer = 'sound/wrong_answer.ogg';
}
