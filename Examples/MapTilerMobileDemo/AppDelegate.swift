//
//  AppDelegate.swift
//  MapTilerMobileDemo
//

import UIKit
import MapTilerSDK

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    struct AppUtility {
        static func lockOrientation(_ orientation: UIInterfaceOrientationMask) {
            if let delegate = UIApplication.shared.delegate as? AppDelegate {
                delegate.orientationLock = orientation
            }
        }

        static func lockOrientationAndRotate(_ orientation: UIInterfaceOrientationMask) {
            self.lockOrientation(orientation)

            let windowScene = UIApplication.shared.connectedScenes.first { $0 is UIWindowScene } as? UIWindowScene
            windowScene?.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
            windowScene?.requestGeometryUpdate(.iOS(interfaceOrientations: orientation))
        }
    }

    var orientationLock = UIInterfaceOrientationMask.all

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let placeholderKey = "YOUR_API_KEY_HERE"

        guard
            let mapTilerAPIKey = Bundle.main.object(forInfoDictionaryKey: "MapTilerAPIKey") as? String,
            mapTilerAPIKey != placeholderKey
        else {
            assertionFailure(
                "API Key not entered in Info.plist file. " +
                "Enter your API Key in Info.plist file under the key 'MapTilerAPIKey' field."
            )

            return true
        }

        Task {
            await MTConfig.shared.setAPIKey(mapTilerAPIKey)
            await MTConfig.shared.setUseEuEndpoints(true)
            await MTConfig.shared.setLogLevel(.debug(verbose: true))

            await MTConfig.shared.setApplicationIdentifier("com.maptilerdemo.app")

            // Pack tools automation (snapshot, validation downloads), only when requested by launch arguments.
            await CalibrationRunner.runLaunchActions()
        }

        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {

        return UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        return orientationLock
    }

    func application(
        _ application: UIApplication,
        handleEventsForBackgroundURLSession identifier: String,
        completionHandler: @escaping () -> Void
    ) {
        MTConfig.handleEventsForBackgroundURLSession(identifier: identifier, completionHandler: completionHandler)
    }
}
