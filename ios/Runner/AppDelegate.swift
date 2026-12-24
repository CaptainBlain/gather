import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Sends `gather://` links straight to the router instead of offering them to plugins first.
  ///
  /// firebase_auth answers every incoming URL by asking for the default Firebase app. The demo
  /// build has none, and in the Firebase build it is not configured until Dart has started, so
  /// either way a link would crash the app.
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    guard url.scheme == "gather" else {
      return super.application(app, open: url, options: options)
    }
    guard let controller = window?.rootViewController as? FlutterViewController else {
      return false
    }
    if controller.isDisplayingFlutterUI {
      controller.pushRoute(url.absoluteString)
    } else {
      // A cold start: the router exists once the first frame has been drawn.
      controller.setFlutterViewDidRenderCallback { [weak controller] in
        controller?.pushRoute(url.absoluteString)
      }
    }
    return true
  }
}
