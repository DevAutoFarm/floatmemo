import AppKit
import SwiftUI

/// NSHostingView subclass with proper window lifecycle handling
class PanelHostingView<Content: View>: NSHostingView<Content> {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()

        // Make the panel key window when view attaches, enabling keyboard input
        if let panel = window as? MemoPanel {
            panel.makeKey()
        }
    }

    /// Allow mouse events to pass through to NSTextView for first responder
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }
}
