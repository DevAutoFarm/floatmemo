import AppKit
import Highlightr

/// Wrapper for Highlightr library to provide code syntax highlighting
class CodeHighlighter {
    private let highlightr: Highlightr?

    init() {
        highlightr = Highlightr()
        highlightr?.setTheme(to: "atom-one-light") // default theme
    }

    /// Detect language from markdown fence (e.g., "```swift" → "swift")
    func detectLanguage(from fence: String) -> String? {
        let lang = fence.trimmingCharacters(in: .whitespaces).lowercased()
        return lang.isEmpty ? nil : lang
    }

    /// Highlight code string for a given language
    func highlight(_ code: String, language: String?) -> NSAttributedString {
        guard let highlightr = highlightr,
              let highlighted = highlightr.highlight(code, as: language) else {
            // Fallback to plain monospace
            return NSAttributedString(string: code, attributes: [
                .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
            ])
        }
        return highlighted
    }

    /// Update theme for dark/light mode
    func setTheme(isDark: Bool) {
        highlightr?.setTheme(to: isDark ? "atom-one-dark" : "atom-one-light")
    }

    /// Get list of supported languages
    var supportedLanguages: [String] {
        highlightr?.supportedLanguages() ?? []
    }
}
