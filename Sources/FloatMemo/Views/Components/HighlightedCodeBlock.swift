import SwiftUI
import AppKit

/// SwiftUI wrapper for displaying Highlightr-colored code in MarkdownUI preview
struct HighlightedCodeBlock: NSViewRepresentable {
    let code: String
    let language: String?
    @Environment(\.colorScheme) private var colorScheme

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        let textView = NSTextView()

        textView.isEditable = false
        textView.isSelectable = true
        textView.backgroundColor = .clear
        textView.drawsBackground = false
        textView.textContainerInset = NSSize(width: 4, height: 4)
        textView.textContainer?.widthTracksTextView = true
        textView.isAutomaticQuoteSubstitutionEnabled = false

        scrollView.documentView = textView
        scrollView.hasVerticalScroller = false
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = false

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }

        let highlighter = CodeHighlighter()
        highlighter.setTheme(isDark: colorScheme == .dark)
        let highlighted = highlighter.highlight(code, language: language)

        textView.textStorage?.setAttributedString(highlighted)
    }
}
