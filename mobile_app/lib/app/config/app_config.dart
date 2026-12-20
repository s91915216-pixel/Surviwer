abstract final class AppConfig {
  static const privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://surviwer-production.up.railway.app/privacy',
  );
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://surviwer-production.up.railway.app',
  );
  static const allowOfflineAccess =
      String.fromEnvironment('ALLOW_OFFLINE_ACCESS', defaultValue: 'true') ==
      'true';
  static final draftStabilityToleranceM =
      double.tryParse(
        const String.fromEnvironment(
          'DRAFT_STABILITY_TOLERANCE_M',
          defaultValue: '0.03',
        ),
      ) ??
      0.03;
  static const apiConnectTimeout = Duration(seconds: 15);
  static const apiReceiveTimeout = Duration(seconds: 30);
}
