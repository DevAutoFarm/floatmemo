import SwiftUI

struct MarkdownToggle: View {
    let isPreviewMode: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isPreviewMode ? "pencil" : "eye")
                .font(.system(size: 12))
        }
        .buttonStyle(.plain)
        .keyboardShortcut("p", modifiers: [.command, .shift])
        .help(isPreviewMode ? "Switch to Edit mode" : "Switch to Preview mode")
        .accessibilityLabel(isPreviewMode ? "Edit mode" : "Preview mode")
    }
}
