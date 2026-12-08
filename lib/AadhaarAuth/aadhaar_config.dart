import 'dart:math';

/// Central configuration for DoIT&C Rajasthan Aadhaar Authentication Mobile SDK v1.0.
///
/// Replace the default placeholders with values issued by DoIT&C / RAJFED
/// (or pass them via `--dart-define`).
class AadhaarConfig {
  AadhaarConfig._();

  /// Application Code issued by DoIT&C (max 32 characters).
  static const String appCode = String.fromEnvironment(
    'AADHAAR_APP_CODE',
    defaultValue: 'YOUR_DOITC_APP_CODE',
  );

  /// 10-character Sub-AUA Code allotted by UIDAI / DoIT&C (used as prefix of 18-char RequestId).
  static const String subAuaCode = String.fromEnvironment(
    'AADHAAR_SUB_AUA_CODE',
    defaultValue: 'PRXXXXXXXX',
  );

  /// Registered Scheme / Purpose code (max 5 characters).
  static const String defaultPurpose = String.fromEnvironment(
    'AADHAAR_PURPOSE',
    defaultValue: 'SCHEM',
  );

  /// Native MethodChannel identifier shared across Flutter, Android, and iOS.
  static const String methodChannelName = 'com.rajfed.qr/aadhaar_auth';

  /// Reference S2S endpoint documented in DoIT&C Mobile SDK v1.0 (called by backend server).
  static const String s2sPreProdUrl =
      'https://aadhaarauthtest.rajasthan.gov.in/GenericFaceAuthApi/api/service';

  /// Generates an 18-character RequestId: 10-char Sub-AUA Code + 8-digit secure random number.
  static String generateRequestId({String? subAua}) {
    final rawPrefix = (subAua ?? subAuaCode).trim();
    final prefix = rawPrefix.length >= 10
        ? rawPrefix.substring(0, 10)
        : rawPrefix.padRight(10, '0');

    final random = Random.secure();
    final suffix = List<int>.generate(8, (_) => random.nextInt(10)).join();
    return '$prefix$suffix';
  }
}
