import AppKit

extension NSScreen {
    /// Stable screen identifier using CGDirectDisplayID
    var stableIdentifier: String {
        let screenNumber = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID ?? 0
        return "display-\(screenNumber)"
    }

    /// Find screen by stable identifier
    static func screen(for identifier: String) -> NSScreen? {
        NSScreen.screens.first { $0.stableIdentifier == identifier }
    }

    /// Get the primary screen's identifier
    static var primaryIdentifier: String {
        NSScreen.main?.stableIdentifier ?? "display-0"
    }
}
