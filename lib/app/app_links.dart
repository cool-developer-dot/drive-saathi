/// The app's public addresses. The store build is refused while either is
/// still an example (see `tool/check_store_build.sh`).
abstract final class AppLinks {
  static const supportEmail = 'support@example.com';

  /// The page holds all three languages.
  static const privacyPolicy = 'https://example.com/drivesaathi/privacy';

  /// The privacy policy, opened at [language].
  static Uri privacyPolicyIn(String language) =>
      Uri.parse('$privacyPolicy#$language');

  static final support = Uri(scheme: 'mailto', path: supportEmail);
}
