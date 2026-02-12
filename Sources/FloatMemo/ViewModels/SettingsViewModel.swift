import SwiftUI
import AppKit
import ServiceManagement

@MainActor
@Observable
class SettingsViewModel {
    var defaultOpacity: Double {
        get { UserDefaults.standard.double(forKey: "defaultOpacity").nonZero ?? AppConstants.Defaults.opacity }
        set { UserDefaults.standard.set(newValue, forKey: "defaultOpacity") }
    }

    var defaultColor: String {
        get { UserDefaults.standard.string(forKey: "defaultColor") ?? AppConstants.Defaults.color }
        set { UserDefaults.standard.set(newValue, forKey: "defaultColor") }
    }

    var defaultFontSize: Int {
        get { let v = UserDefaults.standard.integer(forKey: "defaultFontSize"); return v > 0 ? v : AppConstants.Defaults.fontSize }
        set { UserDefaults.standard.set(newValue, forKey: "defaultFontSize") }
    }

    var appearance: String {
        get { UserDefaults.standard.string(forKey: "appearance") ?? "system" }
        set { UserDefaults.standard.set(newValue, forKey: "appearance") }
    }

    var showInDock: Bool {
        get { UserDefaults.standard.bool(forKey: "showInDock") }
        set {
            UserDefaults.standard.set(newValue, forKey: "showInDock")
            NSApp.setActivationPolicy(newValue ? .regular : .accessory)
        }
    }

    var spaceBehavior: String {
        get { UserDefaults.standard.string(forKey: "spaceBehavior") ?? AppConstants.Defaults.spaceBehavior }
        set { UserDefaults.standard.set(newValue, forKey: "spaceBehavior") }
    }

    var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to \(newValue ? "enable" : "disable") launch at login: \(error)")
            }
        }
    }

    var showLineNumbers: Bool {
        get { UserDefaults.standard.bool(forKey: "showLineNumbers") }
        set { UserDefaults.standard.set(newValue, forKey: "showLineNumbers") }
    }
}

private extension Double {
    var nonZero: Double? { self != 0 ? self : nil }
}
