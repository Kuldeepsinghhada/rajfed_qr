import 'package:flutter/services.dart';
import 'package:rajfed_qr/AadhaarAuth/aadhaar_config.dart';
import 'package:rajfed_qr/AadhaarAuth/models/aadhaar_auth_models.dart';

/// MethodChannel bridge to the native DoIT&C Aadhaar Authentication SDK
/// (`aadhaarauthsdk.aar` on Android and `AadhaarAuthSDK.xcframework` on iOS).
class AadhaarSdkChannel {
  AadhaarSdkChannel._();

  static final AadhaarSdkChannel instance = AadhaarSdkChannel._();

  static const MethodChannel _channel =
      MethodChannel(AadhaarConfig.methodChannelName);

  /// Returns `true` when the native DoIT&C SDK binary is embedded and wired.
  Future<bool> isSdkAvailable() async {
    try {
      final result = await _channel.invokeMethod<bool>('isSdkAvailable');
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Launches the native Aadhaar Authentication SDK with encrypted & signed parameters.
  Future<AadhaarSdkResult> startAuthentication(
    AadhaarEncryptedRequest encryptedRequest,
  ) async {
    try {
      final raw = await _channel.invokeMethod<dynamic>(
        'startAuthentication',
        {
          'appCode': encryptedRequest.appCode,
          'data': encryptedRequest.data,
          'dataSignature': encryptedRequest.dataSignature,
        },
      );

      if (raw is Map) {
        return AadhaarSdkResult.fromMap(raw);
      }

      return const AadhaarSdkResult(
        status: false,
        data: '',
        errorMessage: 'Unexpected empty response from native Aadhaar SDK.',
      );
    } on PlatformException catch (e) {
      return AadhaarSdkResult(
        status: false,
        data: '',
        errorMessage: e.message ?? 'Native Aadhaar SDK error (${e.code}).',
      );
    } on MissingPluginException {
      return const AadhaarSdkResult(
        status: false,
        data: '',
        errorMessage:
            'Aadhaar SDK native channel is not available on this platform.',
      );
    }
  }
}
