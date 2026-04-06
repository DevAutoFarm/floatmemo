import SwiftUI
import AppKit

/// NSScrollView subclass that forwards first responder to its document NSTextView
class FirstResponderScrollView: NSScrollView {
    override var acceptsFirstResponder: Bool { true }

    override func becomeFirstResponder() -> Bool {
        if let textView = documentView as? NSTextView {
            return window?.makeFirstResponder(textView) ?? false
        }
        return super.becomeFirstResponder()
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }
}

/// NSTextView subclass that properly handles first responder in NSPanel
class PanelTextView: NSTextView {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func mouseDown(with event: NSEvent) {
        if !NSApp.isActive {
            NSApp.activate(ignoringOtherApps: true)
        }

        window?.makeKeyAndOrderFront(nil)
        window?.makeFirstResponder(self)

        super.mouseDown(with: event)

        if window?.firstResponder !== self {
            window?.makeFirstResponder(self)
        }
    }

    override var acceptsFirstResponder: Bool { true }

    override func becomeFirstResponder() -> Bool {
        let result = super.becomeFirstResponder()
        // Ensure insertion point is visible
        if result {
            needsDisplay = true
        }
        return result
    }
}

/// NSViewRepresentable wrapper for NSTextView with syntax highlighting and optional line numbers
struct MemoTextView: NSViewRepresentable {
    @Binding var text: String
    var font: NSFont
    var onTextChange: (() -> Void)?
    var showLineNumbers: Bool = false

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = FirstResponderScrollView()

        // Create custom text storage with syntax highlighting
        let storage = MemoTextStorage()
        storage.defaultFont = font

        // Create layout manager and text container
        let layoutManager = NSLayoutManager()
        let container = NSTextContainer(size: NSSize(width: 0, height: CGFloat.greatestFiniteMagnitude))
        container.widthTracksTextView = true

        // Connect the text system components
        storage.addLayoutManager(layoutManager)
        layoutManager.addTextContainer(container)

        // Create text view with custom container (PanelTextView handles first responder in NSPanel)
        let textView = PanelTextView(frame: .zero, textContainer: container)

        // Text view configuration
        textView.isRichText = false
        textView.font = font
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.allowsUndo = true

        // Find bar support (Cmd+F)
        textView.usesFindBar = true
        textView.isIncrementalSearchingEnabled = true

        // Editing and selection
        textView.isEditable = true
        textView.isSelectable = true
        textView.textContainerInset = NSSize(width: 12, height: 12)

        // Appearance
        textView.backgroundColor = .clear
        textView.drawsBackground = false

        // Layout
        textView.autoresizingMask = [.width]

        // Set delegate
        textView.delegate = context.coordinator

        // Set initial text
        textView.string = text

        // Scroll view configuration
        scrollView.documentView = textView
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        scrollView.autohidesScrollers = true

        // Line numbers support
        if showLineNumbers {
            scrollView.hasVerticalRuler = true
            scrollView.rulersVisible = true
            let lineNumberView = LineNumberRulerView(textView: textView)
            scrollView.verticalRulerView = lineNumberView
        }

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }

        // Update text only if changed and not currently being edited
        if textView.string != text && !context.coordinator.isUpdating {
            textView.string = text
        }

        // Update font if needed
        if textView.font != font {
            textView.font = font
            // Also update the text storage's default font
            if let storage = textView.textStorage as? MemoTextStorage {
                storage.defaultFont = font
            }
        }

        // Update line numbers visibility
        if showLineNumbers && scrollView.verticalRulerView == nil {
            scrollView.hasVerticalRuler = true
            scrollView.rulersVisible = true
            let lineNumberView = LineNumberRulerView(textView: textView)
            scrollView.verticalRulerView = lineNumberView
        } else if !showLineNumbers && scrollView.verticalRulerView != nil {
            scrollView.rulersVisible = false
            scrollView.verticalRulerView = nil
        }
    }

    func makeCoordinator() -> MemoTextViewCoordinator {
        MemoTextViewCoordinator(text: $text, onTextChange: onTextChange)
    }
}
