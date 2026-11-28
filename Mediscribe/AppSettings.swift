import Foundation
import UIKit

final class AppSettings {
    static let shared = AppSettings()
    private let defaults = UserDefaults.standard

    enum Key {
        static let physicianName = "physicianDisplayName"
        static let branch = "preferredClinicBranch"
        static let notifications = "notificationsEnabled"
        static let onboarding = "onboardingCompleted"
        static let appearance = "selectedAppearance"
    }

    var physicianName: String {
        get { defaults.string(forKey: Key.physicianName) ?? "Dr. Maria Santos" }
        set { defaults.set(newValue, forKey: Key.physicianName) }
    }

    var branch: String {
        get { defaults.string(forKey: Key.branch) ?? "Main Clinic" }
        set { defaults.set(newValue, forKey: Key.branch) }
    }

    var notificationsEnabled: Bool {
        get { defaults.bool(forKey: Key.notifications) }
        set { defaults.set(newValue, forKey: Key.notifications) }
    }

    var appearance: String {
        get { defaults.string(forKey: Key.appearance) ?? "System" }
        set { defaults.set(newValue, forKey: Key.appearance) }
    }

    func registerDefaults() {
        defaults.register(defaults: [
            Key.physicianName: "Dr. Maria Santos",
            Key.branch: "Main Clinic",
            Key.notifications: true,
            Key.onboarding: false,
            Key.appearance: "System"
        ])
    }

    func applyAppearance(to window: UIWindow?) {
        switch appearance {
        case "Light": window?.overrideUserInterfaceStyle = .light
        case "Dark": window?.overrideUserInterfaceStyle = .dark
        default: window?.overrideUserInterfaceStyle = .unspecified
        }
    }

    func markOnboardingComplete() {
        defaults.set(true, forKey: Key.onboarding)
    }
}
