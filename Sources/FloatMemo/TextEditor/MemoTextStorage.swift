import AppKit

/// Custom NSTextStorage with integrated syntax highlighting for markdown code blocks
class MemoTextStorage: NSTextStorage {
    private let backingStore = NSMutableAttributedString()
    private let highlighter = CodeHighlighter()

    var defaultFont: NSFont = .systemFont(ofSize: 14)
    var highlightingEnabled: Bool = true

    override var string: String {
        backingStore.string
    }

    override func attributes(at location: Int, effectiveRange range: NSRangePointer?) -> [NSAttributedString.Key: Any] {
        backingStore.attributes(at: location, effectiveRange: range)
    }

    override func replaceCharacters(in range: NSRange, with str: String) {
        beginEditing()
        backingStore.replaceCharacters(in: range, with: str)
        edited(.editedCharacters, range: range, changeInLength: str.count - range.length)
        endEditing()
    }

    override func setAttributes(_ attrs: [NSAttributedString.Key: Any]?, range: NSRange) {
        beginEditing()
        backingStore.setAttributes(attrs, range: range)
        edited(.editedAttributes, range: range, changeInLength: 0)
        endEditing()
    }

    /// Process editing to apply syntax highlighting to code blocks
    override func processEditing() {
        super.processEditing()

        guard highlightingEnabled && editedMask.contains(.editedCharacters) else { return }

        // Calculate the range to re-highlight (expand to paragraph boundaries for efficiency)
        let text = string as NSString
        let extendedRange = text.paragraphRange(for: editedRange)

        applySyntaxHighlighting(to: extendedRange)
    }

    /// Apply syntax highlighting to the given range
    private func applySyntaxHighlighting(to range: NSRange) {
        let text = string as NSString
        guard range.location != NSNotFound && range.location + range.length <= text.length else { return }

        // Pattern for markdown fenced code blocks: ```language\ncode\n```
        let pattern = "```([^\\n]*)\\n([\\s\\S]*?)```"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return }

        // First, reset the range to default attributes
        let defaultAttrs: [NSAttributedString.Key: Any] = [
            .font: defaultFont,
            .foregroundColor: NSColor.textColor
        ]
        backingStore.setAttributes(defaultAttrs, range: range)

        // Find all code blocks in the range
        let matches = regex.matches(in: string, range: range)

        for match in matches {
            // Extract language and code
            let languageRange = match.range(at: 1)
            let codeRange = match.range(at: 2)

            guard languageRange.location != NSNotFound && codeRange.location != NSNotFound else { continue }

            let language = text.substring(with: languageRange)
            let code = text.substring(with: codeRange)

            // Detect language from fence
            let detectedLang = highlighter.detectLanguage(from: language)

            // Highlight the code
            guard !code.isEmpty else { continue }

            let highlighted = highlighter.highlight(code, language: detectedLang)

            // Apply highlighting attributes to the code range
            guard highlighted.length > 0 else { continue }
            highlighted.enumerateAttributes(in: NSRange(location: 0, length: highlighted.length)) { attrs, attrRange, _ in
                let targetRange = NSRange(location: codeRange.location + attrRange.location, length: min(attrRange.length, codeRange.length - attrRange.location))
                if targetRange.length > 0 && targetRange.location + targetRange.length <= backingStore.length {
                    backingStore.addAttributes(attrs, range: targetRange)
                }
            }

            // Style the fence markers with secondary color
            let fenceAttrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedSystemFont(ofSize: 12, weight: .light),
                .foregroundColor: NSColor.secondaryLabelColor
            ]

            // Apply to opening fence (``` + language)
            let openFenceLength = 3 + (languageRange.length > 0 ? languageRange.length + 1 : 1)
            let openFenceRange = NSRange(location: match.range.location, length: min(openFenceLength, text.length - match.range.location))
            if openFenceRange.location + openFenceRange.length <= text.length {
                backingStore.addAttributes(fenceAttrs, range: openFenceRange)
            }

            // Apply to closing fence (```)
            let closeFenceStart = codeRange.location + codeRange.length
            let closeFenceRange = NSRange(location: closeFenceStart, length: min(3, text.length - closeFenceStart))
            if closeFenceRange.location + closeFenceRange.length <= text.length {
                backingStore.addAttributes(fenceAttrs, range: closeFenceRange)
            }
        }
    }

    /// Update theme based on appearance
    func updateTheme(isDark: Bool) {
        highlighter.setTheme(isDark: isDark)
        // Re-highlight entire document
        applySyntaxHighlighting(to: NSRange(location: 0, length: length))
    }
}
