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

    /// Make panel key window on click to enable text editing
    override func mouseDown(with event: NSEvent) {
        makeKey()
        super.mouseDown(with: event)
    }
}
