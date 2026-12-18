/// Compile-time configuration.
///
/// Values can be overridden per build with `--dart-define`, which is how a
/// staging build points at a different backend without a code change:
///
/// ```sh
/// flutter build apk --dart-define=APPWRITE_ENDPOINT=https://staging/v1
/// ```
abstract final class AppConfig {
  static const String appName = 'BhadaBook';

  /// The Android applicationId of the **release** build — the store deep link
  /// is built from it, so it must stay the published id.
  ///
  /// Not the id a debug build runs under, and not the iOS bundle id: Apple
  /// bans underscores, so the two differ whenever the project name has one.
  static const String androidApplicationId = 'com.workshop.bhadabook';

  static const String storeListingUrl =
      'https://play.google.com/store/apps/details?id=com.workshop.bhadabook';

  static const String legalese = '© 2026 BhadaBook';
}
