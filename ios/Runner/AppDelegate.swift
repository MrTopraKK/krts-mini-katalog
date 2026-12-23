import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "com.krtsgroup.krts_mini_katalog/store", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "read": result(UserDefaults.standard.string(forKey: "krts_catalog_snapshot"))
        case "write":
          guard let snapshot = call.arguments as? String else {
            result(FlutterError(code: "INVALID_DATA", message: "Missing snapshot", details: nil)); return
          }
          UserDefaults.standard.set(snapshot, forKey: "krts_catalog_snapshot")
          result(nil)
        default: result(FlutterMethodNotImplemented)
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
