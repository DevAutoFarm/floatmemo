import AppKit
import SwiftUI

/// NSTextViewDelegate that synchronizes text changes with SwiftUI binding
class MemoTextViewCoordinator: NSObject, NSTextViewDelegate {
    @Binding var text: String
    var onTextChange: (() -> Void)?
    var isUpdating = false

    init(text: Binding<String>, onTextChange: (() -> Void)?) {
        self._text = text
        self.onTextChange = onTextChange
    }

    func textDidChange(_ notification: Notification) {
        guard let textView = notification.object as? NSTextView else { return }

        // Update binding with new text
        isUpdating = true
        text = textView.string
        isUpdating = false

        // Notify parent of change
        onTextChange?()
    }
}
