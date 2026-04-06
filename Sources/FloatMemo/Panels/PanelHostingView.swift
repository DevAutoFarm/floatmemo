import AppKit
import SwiftUI

/// NSHostingView subclass with proper window lifecycle handling
class PanelHostingView<Content: View>: NSHostingView<Content> {
    override var acceptsFirstResponder: Bool { false }

    /// Allow mouse events to pass through to NSTextView for first responder
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }
}
