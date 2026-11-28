import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        PersistenceController.shared.loadAndSeed()
        AppSettings.shared.registerDefaults()
        let appWindow = UIWindow(frame: UIScreen.main.bounds)
        appWindow.rootViewController = AppRouter.initialViewController()
        window = appWindow
        AppSettings.shared.applyAppearance(to: appWindow)
        appWindow.makeKeyAndVisible()
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}
