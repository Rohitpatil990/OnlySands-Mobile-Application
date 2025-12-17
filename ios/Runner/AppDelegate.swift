import UIKit
import Flutter
// Uncomment the line below after adding Google Maps
// import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Uncomment and add your Google Maps API key
    GMSServices.provideAPIKey("AIzaSyAYk4PG5aLd7jRnyedDg5BYW2MSoKWpE1g")
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
