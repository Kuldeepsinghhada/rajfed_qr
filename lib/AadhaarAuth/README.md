# DoIT&C Aadhaar Authentication Mobile SDK v1.0 Integration

This module implements the **DoIT&C Rajasthan Aadhaar Authentication Mobile SDK v1.0** flow in Flutter (`MethodChannel` + Android `.aar` + iOS `.xcframework`) with hybrid encryption, digital signing, decryption, and S2S status verification handled on the RAJFED backend server.

---

## 1. Architecture Flow

1. **Flutter -> Backend (`Aadhaar/PrepareAuthRequest`)**:
   Flutter sends plaintext `AadhaarAuthRequest` JSON (`appCode`, 18-char `requestId`, `requestType`, `aadhaarNo`, `purpose`, `authModality`, optional `pi*`/`pa*` fields).
   The backend encrypts it with DoIT&C's public key (AES-256-GCM + RSA wrapped key) and signs it with Sub-AUA's signing private key.
2. **Flutter -> Native SDK (`com.rajfed.qr/aadhaar_auth`)**:
   Flutter calls `AadhaarSdkChannel.instance.startAuthentication(...)` with `{ appCode, data, dataSignature }`, launching `AddhaarAuthServices` (Android) / `AadhaarAuthServices` (iOS).
3. **Flutter -> Backend (`Aadhaar/VerifySdkResponse`)**:
   The SDK returns `AuthFinalResult(status, data, errorMessage)`. Flutter sends `data` (encrypted with Sub-AUA's public key) to the backend.
   The backend decrypts `data`, checks `ResponseCode == "200"`, calls DoIT&C's S2S API (`https://aadhaarauthtest.rajasthan.gov.in/GenericFaceAuthApi/api/service` for Pre-Prod), decrypts the S2S response, and returns `AadhaarS2SResponse` JSON to Flutter.

---

## 2. Configuration

Update defaults in `lib/AadhaarAuth/aadhaar_config.dart` or pass via `--dart-define`:

- `AADHAAR_APP_CODE`: Application Code issued by DoIT&C (max 32 chars)
- `AADHAAR_SUB_AUA_CODE`: 10-char Sub-AUA Code allotted by UIDAI / DoIT&C
- `AADHAAR_PURPOSE`: Registered 5-char Scheme / Purpose code

Update backend endpoint paths if needed in `lib/APIService/api_endpoint.dart`:

- `APIEndPoint.aadhaarPrepareRequest` (`Aadhaar/PrepareAuthRequest`)
- `APIEndPoint.aadhaarVerifyResponse` (`Aadhaar/VerifySdkResponse`)

---

## 3. Native Binary & Console Setup Checklist

### Android (`aadhaarauthsdk.aar`)
1. Copy `aadhaarauthsdk.aar` (downloaded from SSO Aadhaar Authentication portal) to:
   `android/app/libs/aadhaarauthsdk.aar`
2. `android/app/build.gradle` already sets `minSdk >= 28` and automatically links `libs/aadhaarauthsdk.aar` + all required dependencies (`security-crypto`, `okhttp`, `gson`, `play:integrity`, etc.) when the file exists.
3. In `android/app/src/main/kotlin/com/example/rajfed_qr/AadhaarAuthBridge.kt`:
   - Verify the package name inside `aadhaarauthsdk.aar` (`com.doitc.aadhaarauthsdk` placeholder).
   - Uncomment the SDK imports, `authLauncher`, `authLauncher.launch(...)`, and `onSdkResult(...)`.
4. Complete **Play Integrity Configuration** (Annexure-B of Android PDF):
   - Link Google Cloud Project in Play Console and enable Google Play Integrity API.
   - Create a Service Account JSON key and submit Package Name, Cloud Project Number, Service Account JSON, and APK/AAB SHA-256 fingerprint to DoIT&C.

### iOS (`AadhaarAuthSDK.xcframework`)
1. Open `ios/Runner.xcworkspace` in Xcode.
2. Drag `AadhaarAuthSDK.xcframework` into the `Runner` target under **Frameworks, Libraries, and Embedded Content** and set it to **Embed & Sign**.
3. Ensure Deployment Target is **iOS 15.0+** (currently `15.6` in `ios/Podfile`).
4. Under **Signing & Capabilities**, add the **App Attest** capability and share Bundle ID + Apple Team ID with DoIT&C.
5. `ios/Runner/Info.plist` already contains `NSLocationWhenInUseUsageDescription`, `LSApplicationQueriesSchemes` (`FaceRDLib`), `CFBundleURLTypes` (`DOITCGenericFaceAuth`), and `AadhaarSDK_FaceRDCallbackScheme`.
   *(Note: iOS SDK v1.0 supports OTP, Face, PI, and PA; Fingerprint and Iris RD are Android-only.)*

---

## 4. Backend API Contract

### A. `POST Aadhaar/PrepareAuthRequest`
**Request from Flutter** (exact 23-field JSON per Section 3.3.A / 3.2.A):
```json
{
  "appCode": "YOUR_DOITC_APP_CODE",
  "requestId": "PRXXXXXXXX12345678",
  "requestType": 2,
  "aadhaarNo": "123456789012",
  "purpose": "SCHEM",
  "authModality": "0",
  "piName": "", "piLName": "", "piDob": "", "piGender": "", "piAge": "", "piPhone": "", "piEmail": "",
  "paCo": "", "paHouse": "", "paStreet": "", "paLm": "", "paLoc": "", "paVtc": "", "paSubdist": "", "paDist": "", "paPc": "", "paPo": ""
}
```

**Expected Response to Flutter**:
```json
{
  "appCode": "YOUR_DOITC_APP_CODE",
  "requestId": "PRXXXXXXXX12345678",
  "data": "{\"CI\":\"DDMMYYYY\",\"Value\":\"<wrappedKeyBase64:cipherTextBase64>\"}",
  "dataSignature": "{\"CI\":\"DDMMYYYY\",\"Value\":\"<Base64Signature>\"}"
}
```
*(Backend must generate `Data` using AES-256-GCM 32-byte key + 12-byte IV wrapped with DoIT&C public key, and `Signature` using Sub-AUA signing certificate.)*

### B. `POST Aadhaar/VerifySdkResponse`
**Request from Flutter**:
```json
{
  "appCode": "YOUR_DOITC_APP_CODE",
  "requestId": "PRXXXXXXXX12345678",
  "encryptedSdkResponse": "{\"CI\":\"...\",\"Value\":\"<wrappedKeyBase64:cipherTextBase64>\"}"
}
```

**Backend steps**:
1. Decrypt `encryptedSdkResponse` using Sub-AUA private key + AES-GCM.
2. Confirm `ResponseCode == "200"` and valid `RequestId`.
3. Encrypt & sign `{ "AppCode": "...", "RequestId": "..." }` and POST to DoIT&C S2S URL (`https://aadhaarauthtest.rajasthan.gov.in/GenericFaceAuthApi/api/service` for Pre-Prod).
4. Decrypt S2S response and return the 45-field JSON (`RequestId`, `AppCode`, `TrnNo`, `Status`, `Message`, `ResponseCode`, `AuthModality`, `UUID`, `UidToken`, `Name`, `Dob`, `Gender`, `Pht`, `Name_Hi`, etc.) to Flutter.

---

## 5. Usage in App Flows

### Open Standalone Screen
```dart
Navigator.pushNamed(context, AadhaarAuthScreen.routeName);
```

### Open Screen and Receive Result (e.g. from Registration or Operator Flow)
```dart
final AadhaarS2SResponse? result = await Navigator.push<AadhaarS2SResponse>(
  context,
  MaterialPageRoute(
    builder: (_) => const AadhaarAuthScreen(
      initialRequestType: AadhaarRequestType.eKyc,
      initialModalities: {AadhaarAuthModality.otp, AadhaarAuthModality.face},
      returnResultOnSuccess: true,
    ),
  ),
);
```

### Headless Service Call
```dart
final flowResult = await AadhaarAuthService.instance.authenticate(
  AadhaarAuthRequest(
    appCode: AadhaarConfig.appCode,
    requestId: AadhaarConfig.generateRequestId(),
    requestType: AadhaarRequestType.yesNoAuth.code,
    purpose: AadhaarConfig.defaultPurpose,
    authModality: AadhaarAuthModality.formatModalities({AadhaarAuthModality.otp}),
  ),
);
```
