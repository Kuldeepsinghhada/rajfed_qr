import 'dart:convert';

/// Request type per DoIT&C Mobile SDK v1.0 specification.
enum AadhaarRequestType {
  yesNoAuth(1, 'Yes/No Authentication'),
  eKyc(2, 'e-KYC Authentication');

  const AadhaarRequestType(this.code, this.label);

  final int code;
  final String label;

  static AadhaarRequestType fromCode(int? code) {
    return AadhaarRequestType.values.firstWhere(
      (e) => e.code == code,
      orElse: () => AadhaarRequestType.yesNoAuth,
    );
  }
}

/// Authentication modality codes per DoIT&C Mobile SDK v1.0 specification.
enum AadhaarAuthModality {
  all('0', 'All Modes'),
  otp('1', 'OTP'),
  face('2', 'Face'),
  finger('3', 'Fingerprint'),
  iris('4', 'Iris'),
  pi('5', 'Personal Identity (PI)'),
  pa('6', 'Personal Address (PA)');

  const AadhaarAuthModality(this.code, this.label);

  final String code;
  final String label;

  /// Formats selected modalities as `"0"` or comma-separated sorted codes e.g. `"1,2"`.
  static String formatModalities(Set<AadhaarAuthModality> modalities) {
    if (modalities.isEmpty || modalities.contains(AadhaarAuthModality.all)) {
      return AadhaarAuthModality.all.code;
    }
    final codes = modalities.map((m) => m.code).toList()..sort();
    return codes.join(',');
  }
}

/// Plaintext authentication request payload sent to backend for encryption & signing
/// (Section 3.3.A Android / Section 3.2.A iOS).
class AadhaarAuthRequest {
  const AadhaarAuthRequest({
    required this.appCode,
    required this.requestId,
    required this.requestType,
    this.aadhaarNo = '',
    required this.purpose,
    this.authModality = '0',
    this.piName = '',
    this.piLName = '',
    this.piDob = '',
    this.piGender = '',
    this.piAge = '',
    this.piPhone = '',
    this.piEmail = '',
    this.paCo = '',
    this.paHouse = '',
    this.paStreet = '',
    this.paLm = '',
    this.paLoc = '',
    this.paVtc = '',
    this.paSubdist = '',
    this.paDist = '',
    this.paPc = '',
    this.paPo = '',
  });

  final String appCode;
  final String requestId;
  final int requestType;
  final String aadhaarNo;
  final String purpose;
  final String authModality;

  // Personal Identity (PI) modality fields
  final String piName;
  final String piLName;
  final String piDob;
  final String piGender;
  final String piAge;
  final String piPhone;
  final String piEmail;

  // Personal Address (PA) modality fields
  final String paCo;
  final String paHouse;
  final String paStreet;
  final String paLm;
  final String paLoc;
  final String paVtc;
  final String paSubdist;
  final String paDist;
  final String paPc;
  final String paPo;

  Map<String, dynamic> toJson() {
    return {
      'appCode': appCode,
      'requestId': requestId,
      'requestType': requestType,
      'aadhaarNo': aadhaarNo,
      'purpose': purpose,
      'authModality': authModality,
      'piName': piName,
      'piLName': piLName,
      'piDob': piDob,
      'piGender': piGender,
      'piAge': piAge,
      'piPhone': piPhone,
      'piEmail': piEmail,
      'paCo': paCo,
      'paHouse': paHouse,
      'paStreet': paStreet,
      'paLm': paLm,
      'paLoc': paLoc,
      'paVtc': paVtc,
      'paSubdist': paSubdist,
      'paDist': paDist,
      'paPc': paPc,
      'paPo': paPo,
    };
  }

  /// Validates field constraints from DoIT&C Mobile SDK v1.0 specification.
  /// Returns `null` when valid, or a descriptive validation error message.
  String? validate() {
    final trimmedAppCode = appCode.trim();
    if (trimmedAppCode.isEmpty) {
      return 'appCode is mandatory.';
    }
    if (trimmedAppCode.length > 32) {
      return 'appCode must not exceed 32 characters.';
    }

    final trimmedReqId = requestId.trim();
    if (trimmedReqId.length != 18) {
      return 'requestId must be exactly 18 characters (Sub-AUA Code + 8 digits).';
    }

    if (requestType != 1 && requestType != 2) {
      return 'requestType must be 1 (Yes/No Auth) or 2 (e-KYC Auth).';
    }

    final trimmedPurpose = purpose.trim();
    if (trimmedPurpose.isEmpty) {
      return 'purpose (Scheme Code) is mandatory.';
    }
    if (trimmedPurpose.length > 5) {
      return 'purpose (Scheme Code) must not exceed 5 characters.';
    }

    final trimmedAadhaar = aadhaarNo.trim();
    if (trimmedAadhaar.isNotEmpty) {
      if (!RegExp(r'^\d{12,19}$').hasMatch(trimmedAadhaar)) {
        return 'aadhaarNo must be 12 to 19 digits (Aadhaar / VID / Ref No).';
      }
    }

    if (piGender.trim().isNotEmpty &&
        !['M', 'F', 'T'].contains(piGender.trim().toUpperCase())) {
      return 'piGender must be M, F, or T.';
    }

    if (piDob.trim().isNotEmpty &&
        !RegExp(r'^(\d{4}|\d{4}-\d{2}-\d{2})$').hasMatch(piDob.trim())) {
      return 'piDob must be in YYYY-MM-DD or YYYY format.';
    }

    if (piAge.trim().isNotEmpty && int.tryParse(piAge.trim()) == null) {
      return 'piAge must be a valid integer.';
    }

    if (paPc.trim().isNotEmpty &&
        !RegExp(r'^\d{6}$').hasMatch(paPc.trim())) {
      return 'paPc (PIN Code) must be 6 digits.';
    }

    return null;
  }
}

/// Encrypted and digitally signed payload returned by backend to launch the native SDK.
class AadhaarEncryptedRequest {
  const AadhaarEncryptedRequest({
    required this.appCode,
    required this.requestId,
    required this.data,
    required this.dataSignature,
  });

  final String appCode;
  final String requestId;
  final String data;
  final String dataSignature;

  factory AadhaarEncryptedRequest.fromJson(
    Map<String, dynamic> json, {
    required String fallbackAppCode,
    required String fallbackRequestId,
  }) {
    String encodeField(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      return jsonEncode(value);
    }

    final resolvedAppCode =
        (json['appCode'] ?? json['AppCode'] ?? fallbackAppCode).toString();
    final resolvedRequestId =
        (json['requestId'] ?? json['RequestId'] ?? fallbackRequestId).toString();

    final rawData = json['data'] ?? json['Data'];
    final rawSig =
        json['dataSignature'] ?? json['signature'] ?? json['Signature'];

    return AadhaarEncryptedRequest(
      appCode: resolvedAppCode,
      requestId: resolvedRequestId,
      data: encodeField(rawData),
      dataSignature: encodeField(rawSig),
    );
  }
}

/// Result returned asynchronously by the native DoIT&C Mobile SDK (`AuthFinalResult`).
class AadhaarSdkResult {
  const AadhaarSdkResult({
    required this.status,
    required this.data,
    required this.errorMessage,
  });

  final bool status;
  final String data;
  final String errorMessage;

  factory AadhaarSdkResult.fromMap(Map<dynamic, dynamic> map) {
    final rawStatus = map['status'];
    final bool parsedStatus = rawStatus is bool
        ? rawStatus
        : rawStatus.toString().toLowerCase() == 'true';

    return AadhaarSdkResult(
      status: parsedStatus,
      data: (map['data'] ?? '').toString(),
      errorMessage: (map['errorMessage'] ?? '').toString(),
    );
  }
}

/// Decrypted final response returned by backend after S2S call to DoIT&C AUA
/// (Section 4 of Mobile SDK v1.0 specification, all 45 fields).
class AadhaarS2SResponse {
  const AadhaarS2SResponse({
    this.requestId = '',
    this.appCode = '',
    this.trnNo = '',
    this.status = '',
    this.message = '',
    this.responseCode = '',
    this.authModality = '',
    this.purpose = '',
    this.uuid = '',
    this.uidToken = '',
    this.requestType = 0,
    this.uidaiResponseCode = '',
    this.name = '',
    this.dob = '',
    this.gender = '',
    this.co = '',
    this.house = '',
    this.street = '',
    this.lm = '',
    this.loc = '',
    this.vtc = '',
    this.dist = '',
    this.state = '',
    this.pc = '',
    this.ms = '',
    this.pht = '',
    this.nameHi = '',
    this.coHi = '',
    this.houseHi = '',
    this.streetHi = '',
    this.lmHi = '',
    this.locHi = '',
    this.vtcHi = '',
    this.distHi = '',
    this.stateHi = '',
    this.pcHi = '',
    this.poHi = '',
    this.dc = '',
    this.deviceDpId = '',
    this.deviceMi = '',
    this.deviceSrNo = '',
    this.isResidentForeigner = '',
    this.aadhaarExpiryDate = '',
    this.latitude = '',
    this.longitude = '',
  });

  final String requestId;
  final String appCode;
  final String trnNo;
  final String status;
  final String message;
  final String responseCode;
  final String authModality;
  final String purpose;
  final String uuid;
  final String uidToken;
  final int requestType;
  final String uidaiResponseCode;

  // e-KYC English demographic & address fields
  final String name;
  final String dob;
  final String gender;
  final String co;
  final String house;
  final String street;
  final String lm;
  final String loc;
  final String vtc;
  final String dist;
  final String state;
  final String pc;
  final String ms;
  final String pht;

  // e-KYC Hindi / local language fields
  final String nameHi;
  final String coHi;
  final String houseHi;
  final String streetHi;
  final String lmHi;
  final String locHi;
  final String vtcHi;
  final String distHi;
  final String stateHi;
  final String pcHi;
  final String poHi;

  // Device & metadata fields
  final String dc;
  final String deviceDpId;
  final String deviceMi;
  final String deviceSrNo;
  final String isResidentForeigner;
  final String aadhaarExpiryDate;
  final String latitude;
  final String longitude;

  bool get isSuccess => status.trim().toUpperCase() == 'Y';

  String get formattedAddress {
    final parts = [co, house, street, lm, loc, vtc, dist, state, pc]
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return parts.join(', ');
  }

  factory AadhaarS2SResponse.fromJson(Map<String, dynamic> json) {
    String str(String pascal, [String? camel]) {
      final val = json[pascal] ?? (camel != null ? json[camel] : null);
      return val == null ? '' : val.toString();
    }

    int parseInt(String pascal, [String? camel]) {
      final val = json[pascal] ?? (camel != null ? json[camel] : null);
      if (val is int) return val;
      return int.tryParse(val?.toString() ?? '') ?? 0;
    }

    return AadhaarS2SResponse(
      requestId: str('RequestId', 'requestId'),
      appCode: str('AppCode', 'appCode'),
      trnNo: str('TrnNo', 'trnNo'),
      status: str('Status', 'status'),
      message: str('Message', 'message'),
      responseCode: str('ResponseCode', 'responseCode'),
      authModality: str('AuthModality', 'authModality'),
      purpose: str('Purpose', 'purpose'),
      uuid: str('UUID', 'uuid'),
      uidToken: str('UidToken', 'uidToken'),
      requestType: parseInt('RequestType', 'requestType'),
      uidaiResponseCode: str('UIDAIResponseCode', 'uidaiResponseCode'),
      name: str('Name', 'name'),
      dob: str('Dob', 'dob'),
      gender: str('Gender', 'gender'),
      co: str('CO', 'co'),
      house: str('House', 'house'),
      street: str('Street', 'street'),
      lm: str('Lm', 'lm'),
      loc: str('Loc', 'loc'),
      vtc: str('Vtc', 'vtc'),
      dist: str('Dist', 'dist'),
      state: str('State', 'state'),
      pc: str('Pc', 'pc'),
      ms: str('Ms', 'ms'),
      pht: str('Pht', 'pht'),
      nameHi: str('Name_Hi', 'nameHi'),
      coHi: str('CO_Hi', 'coHi'),
      houseHi: str('House_Hi', 'houseHi'),
      streetHi: str('Street_Hi', 'streetHi'),
      lmHi: str('Lm_Hi', 'lmHi'),
      locHi: str('Loc_Hi', 'locHi'),
      vtcHi: str('Vtc_Hi', 'vtcHi'),
      distHi: str('Dist_Hi', 'distHi'),
      stateHi: str('State_Hi', 'stateHi'),
      pcHi: str('Pc_Hi', 'pcHi'),
      poHi: str('Po_Hi', 'poHi'),
      dc: str('Dc', 'dc'),
      deviceDpId: str('DeviceDpId', 'deviceDpId'),
      deviceMi: str('DeviceMi', 'deviceMi'),
      deviceSrNo: str('DeviceSrNo', 'deviceSrNo'),
      isResidentForeigner: str('IsResidentForeigner', 'isResidentForeigner'),
      aadhaarExpiryDate: str('aadhaarExpiryDate', 'aadhaarExpiryDate'),
      latitude: str('Latitude', 'latitude'),
      longitude: str('Longitude', 'longitude'),
    );
  }
}

/// DoIT&C Aadhaar Authentication gateway error codes (Section 4, page 14/15).
class AadhaarErrorCodes {
  AadhaarErrorCodes._();

  static const Map<String, String> codes = {
    'AA-110': 'Request decryption failed.',
    'AA-111': 'Timestamp is invalid, expired, or outside the permitted +/- 5-minute window.',
    'AA-115': 'Nonce is missing or has already been used.',
    'AA-128': 'Client encryption certificate is not configured.',
    'AA-201': 'AppCode is invalid or inactive.',
    'AA-202': 'Caller is unauthorized, including IP-whitelist rejection.',
    'AA-221': 'Request signature is invalid.',
  };

  static String describe(String? code, [String? fallback]) {
    if (code != null && codes.containsKey(code)) {
      return '$code: ${codes[code]}';
    }
    if (fallback != null && fallback.trim().isNotEmpty) {
      return code != null && code.trim().isNotEmpty ? '$code: $fallback' : fallback;
    }
    return code?.trim().isNotEmpty == true ? code! : 'Unknown Aadhaar error';
  }
}
