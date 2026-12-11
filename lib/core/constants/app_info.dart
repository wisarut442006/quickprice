/// Static app metadata shown in the About & Privacy dialog.
abstract final class AppInfo {
  /// Thai display name (also used as the Android launcher label).
  static const String appName = 'ตาชั่งคิดเงิน';

  /// English display name.
  static const String appNameEn = 'Market Scale & Quick Price';

  /// Keep in sync with `version:` in pubspec.yaml.
  static const String version = '1.0.0';

  /// Date the privacy policy text below took effect.
  static const String policyEffectiveDate = '8 ธันวาคม 2569 (8 December 2026)';
}
