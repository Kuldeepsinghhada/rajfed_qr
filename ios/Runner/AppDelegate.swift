import Flutter
import UIKit

#if canImport(AadhaarAuthSDK)
import AadhaarAuthSDK
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let aadhaarChannelName = "com.rajfed.qr/aadhaar_auth"
  private var aadhaarChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: aadhaarChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handleAadhaarMethodCall(call, result: result)
    }
    aadhaarChannel = channel
  }

  private func handleAadhaarMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSdkAvailable":
      #if canImport(AadhaarAuthSDK)
      result(true)
      #else
      result(false)
      #endif

    case "startAuthentication":
      guard let args = call.arguments as? [String: Any],
            let appCode = args["appCode"] as? String, !appCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let data = args["data"] as? String, !data.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let dataSignature = args["dataSignature"] as? String, !dataSignature.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      else {
        result([
          "status": false,
          "data": "",
          "errorMessage": "appCode, data, and dataSignature are required."
        ])
        return
      }

      #if canImport(AadhaarAuthSDK)
      DispatchQueue.main.async {
        guard let presenter = Self.topViewController() else {
          result([
            "status": false,
            "data": "",
            "errorMessage": "Unable to locate active root view controller."
          ])
          return
        }

        let services = AadhaarAuthServices(
          appCode: appCode,
          data: data,
          dataSignature: dataSignature
        )

        AadhaarAuth.start(from: presenter, services: services) { sdkResult in
          DispatchQueue.main.async {
            result([
              "status": sdkResult.status,
              "data": sdkResult.data ?? "",
              "errorMessage": sdkResult.errorMessage ?? ""
            ])
          }
        }
      }
      #else
      result([
        "status": false,
        "data": "",
        "errorMessage": "Aadhaar iOS SDK (AadhaarAuthSDK.xcframework) is not embedded in Xcode yet. Add AadhaarAuthSDK.xcframework under Frameworks, Libraries, and Embedded Content (Embed & Sign)."
      ])
      #endif

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func topViewController(base: UIViewController? = nil) -> UIViewController? {
    let root: UIViewController?
    if let base = base {
      root = base
    } else {
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      let activeScene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
      let keyWindow = activeScene?.windows.first { $0.isKeyWindow } ?? activeScene?.windows.first
      root = keyWindow?.rootViewController
    }

    if let nav = root as? UINavigationController {
      return topViewController(base: nav.visibleViewController)
    }
    if let tab = root as? UITabBarController, let selected = tab.selectedViewController {
      return topViewController(base: selected)
    }
    if let presented = root?.presentedViewController {
      return topViewController(base: presented)
    }
    return root
  }
}
