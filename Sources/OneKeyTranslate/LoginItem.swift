import Foundation
import ServiceManagement

/// Opening the app when the Mac starts. It is registered with macOS as a login item (System Settings →
/// General → Login Items), which turns it on the first time the app runs; after that only the menu
/// or System Settings change it.
enum LoginItem {
    private static let configuredKey = "launchAtLoginConfigured"

    static var status: SMAppService.Status { SMAppService.mainApp.status }

    static var isEnabled: Bool { status == .enabled }

    /// macOS has the item but waits for the user to allow it in System Settings.
    static var needsApproval: Bool { status == .requiresApproval }

    static func enableOnFirstLaunch() throws {
        guard !UserDefaults.standard.bool(forKey: configuredKey) else { return }
        try set(true)
    }

    static func set(_ on: Bool) throws {
        if on {
            try SMAppService.mainApp.register()
        } else if status != .notRegistered {
            try SMAppService.mainApp.unregister()
        }
        UserDefaults.standard.set(true, forKey: configuredKey)
    }

    static func openSystemSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }

    static var statusName: String {
        switch status {
        case .enabled: return "enabled"
        case .requiresApproval: return "requiresApproval"
        case .notRegistered: return "notRegistered"
        case .notFound: return "notFound"
        @unknown default: return "unknown"
        }
    }
}
