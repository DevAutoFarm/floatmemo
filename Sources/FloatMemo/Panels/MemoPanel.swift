import AppKit

/// Custom NSPanel subclass for floating memo windows
/// Configured to stay on top, not hide on deactivate, and float across all spaces
class MemoPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.titled, .closable, .resizable, .nonactivatingPanel, .utilityWindow],
            backing: .buffered,
            defer: false
        )

        // Floating window configuration
        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isFloatingPanel = true
        self.hidesOnDeactivate = false
        self.isMovableByWindowBackground = true

        // Appearance configuration
        self.titlebarAppearsTransparent = true
        self.titleVisibility = .hidden
        self.isOpaque = false
        self.backgroundColor = .clear

        // Size constraints
        self.minSize = NSSize(
            width: AppConstants.Window.minWidth,
            height: AppConstants.Window.minHeight
        )
    }

    /// Allow panel to become key window for text editing
    override var canBecomeKey: Bool { true }

    /// Panel should not become main window
    override var canBecomeMain: Bool { false }

    /// Non-activating panels still need the app to become active before the
    /// window server will deliver keyboard events to the text view.
    override func sendEvent(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            if !NSApp.isActive {
                NSApp.activate(ignoringOtherApps: true)
            }

            if !isKeyWindow {
                makeKeyAndOrderFront(nil)
            }
        default:
            break
        }

        super.sendEvent(event)
    }
}
