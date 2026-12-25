import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  static var carPlayChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "tr.gov.egm.polis_radyosu/carplay",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    AppDelegate.carPlayChannel = channel

    // CarPlay telefon arayüzü açılmadan önce yerel AVPlayer ile çalıyorsa
    // oynatmayı kesintisiz şekilde Flutter oynatıcısına devret.
    if let activeStation = CarPlaySceneDelegate.takeOverStandalonePlayback() {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
        channel.invokeMethod("play", arguments: activeStation)
      }
    }
  }
}
