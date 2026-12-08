import 'package:rajfed_qr/APIService/api_endpoint.dart';
import 'package:rajfed_qr/APIService/api_service.dart';
import 'package:rajfed_qr/AadhaarAuth/aadhaar_sdk_channel.dart';
import 'package:rajfed_qr/AadhaarAuth/models/aadhaar_auth_models.dart';
import 'package:rajfed_qr/models/APIModel/api_response.dart';
import 'package:rajfed_qr/utils/enums.dart';

/// Stage at which the Aadhaar authentication flow stopped on failure.
enum AadhaarAuthStage {
  validation,
  prepareRequest,
  nativeSdk,
  verifyS2S,
}

/// Combined outcome of the 3-step Mobile SDK + Backend Aadhaar authentication flow.
class AadhaarAuthFlowResult {
  const AadhaarAuthFlowResult({
    required this.success,
    this.s2sResponse,
    this.sdkResult,
    this.errorMessage = '',
    this.failedStage,
  });

  final bool success;
  final AadhaarS2SResponse? s2sResponse;
  final AadhaarSdkResult? sdkResult;
  final String errorMessage;
  final AadhaarAuthStage? failedStage;
}

/// Service orchestrating the DoIT&C Mobile SDK v1.0 authentication flow:
/// 1. Send plaintext [AadhaarAuthRequest] to backend -> receive encrypted & signed payload.
/// 2. Launch native Android/iOS DoIT&C SDK via [AadhaarSdkChannel].
/// 3. Forward encrypted SDK result to backend -> backend decrypts & calls S2S API.
class AadhaarAuthService {
  AadhaarAuthService._();

  static final AadhaarAuthService instance = AadhaarAuthService._();

  /// Step 1: Ask backend to encrypt (DoIT&C public key) & sign (Sub-AUA key) the request JSON.
  Future<APIResponse> prepareAuthRequest(AadhaarAuthRequest request) async {
    final validationError = request.validate();
    if (validationError != null) {
      return APIResponse(false, null, validationError);
    }

    final response = await ApiService.instance.apiCall(
      APIEndPoint.aadhaarPrepareRequest,
      HttpRequestType.post,
      request.toJson(),
    );

    if (!response.status) {
      return response;
    }

    final payloadMap = _extractMap(response.data);
    if (payloadMap == null) {
      return APIResponse(
        false,
        null,
        'Invalid PrepareAuthRequest response format from backend.',
      );
    }

    final encryptedRequest = AadhaarEncryptedRequest.fromJson(
      payloadMap,
      fallbackAppCode: request.appCode,
      fallbackRequestId: request.requestId,
    );

    if (encryptedRequest.data.isEmpty ||
        encryptedRequest.dataSignature.isEmpty) {
      return APIResponse(
        false,
        null,
        'Backend response is missing encrypted data or signature.',
      );
    }

    return APIResponse(true, encryptedRequest, '');
  }

  /// Step 2: Invoke the native DoIT&C Mobile SDK.
  Future<AadhaarSdkResult> launchSdk(
    AadhaarEncryptedRequest encryptedRequest,
  ) {
    return AadhaarSdkChannel.instance.startAuthentication(encryptedRequest);
  }

  /// Step 3: Send the encrypted SDK output (`AuthFinalResult.data`) to backend
  /// so backend can decrypt it, check ResponseCode == 200, and call DoIT&C S2S API.
  Future<APIResponse> verifySdkResponse({
    required String appCode,
    required String requestId,
    required String encryptedSdkData,
  }) async {
    if (encryptedSdkData.trim().isEmpty) {
      return APIResponse(false, null, 'Empty encrypted SDK response data.');
    }

    final response = await ApiService.instance.apiCall(
      APIEndPoint.aadhaarVerifyResponse,
      HttpRequestType.post,
      {
        'appCode': appCode,
        'requestId': requestId,
        'encryptedSdkResponse': encryptedSdkData,
      },
    );

    if (!response.status) {
      return response;
    }

    final payloadMap = _extractMap(response.data);
    if (payloadMap == null) {
      return APIResponse(
        false,
        null,
        'Invalid VerifySdkResponse format from backend.',
      );
    }

    final s2s = AadhaarS2SResponse.fromJson(payloadMap);
    return APIResponse(true, s2s, '');
  }

  /// Runs the full 3-step Aadhaar authentication flow end-to-end.
  Future<AadhaarAuthFlowResult> authenticate(AadhaarAuthRequest request) async {
    final validationError = request.validate();
    if (validationError != null) {
      return AadhaarAuthFlowResult(
        success: false,
        errorMessage: validationError,
        failedStage: AadhaarAuthStage.validation,
      );
    }

    // Step 1: Backend prepares encrypted & signed request
    final prepareRes = await prepareAuthRequest(request);
    if (!prepareRes.status || prepareRes.data is! AadhaarEncryptedRequest) {
      return AadhaarAuthFlowResult(
        success: false,
        errorMessage: prepareRes.error.isNotEmpty
            ? prepareRes.error
            : 'Failed to prepare encrypted Aadhaar request.',
        failedStage: AadhaarAuthStage.prepareRequest,
      );
    }
    final encryptedRequest = prepareRes.data as AadhaarEncryptedRequest;

    // Step 2: Launch native DoIT&C Mobile SDK
    final sdkResult = await launchSdk(encryptedRequest);
    if (!sdkResult.status) {
      return AadhaarAuthFlowResult(
        success: false,
        sdkResult: sdkResult,
        errorMessage: sdkResult.errorMessage.isNotEmpty
            ? sdkResult.errorMessage
            : 'Aadhaar SDK authentication did not complete.',
        failedStage: AadhaarAuthStage.nativeSdk,
      );
    }

    // Step 3: Backend decrypts SDK result & executes DoIT&C S2S API call
    final verifyRes = await verifySdkResponse(
      appCode: encryptedRequest.appCode,
      requestId: encryptedRequest.requestId,
      encryptedSdkData: sdkResult.data,
    );

    if (!verifyRes.status || verifyRes.data is! AadhaarS2SResponse) {
      return AadhaarAuthFlowResult(
        success: false,
        sdkResult: sdkResult,
        errorMessage: verifyRes.error.isNotEmpty
            ? verifyRes.error
            : 'Failed to verify Aadhaar authentication result.',
        failedStage: AadhaarAuthStage.verifyS2S,
      );
    }

    final s2s = verifyRes.data as AadhaarS2SResponse;
    if (!s2s.isSuccess) {
      return AadhaarAuthFlowResult(
        success: false,
        s2sResponse: s2s,
        sdkResult: sdkResult,
        errorMessage: AadhaarErrorCodes.describe(
          s2s.responseCode,
          s2s.message,
        ),
        failedStage: AadhaarAuthStage.verifyS2S,
      );
    }

    return AadhaarAuthFlowResult(
      success: true,
      s2sResponse: s2s,
      sdkResult: sdkResult,
    );
  }

  /// Unwraps either a direct map or a `{ "data": { ... } }` / `{ "response": { ... } }` envelope.
  Map<String, dynamic>? _extractMap(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final inner = map['data'] ?? map['response'] ?? map['result'];
    if (inner is Map &&
        !map.containsKey('Value') &&
        !map.containsKey('dataSignature') &&
        !map.containsKey('Status') &&
        !map.containsKey('status')) {
      return Map<String, dynamic>.from(inner);
    }
    return map;
  }
}
