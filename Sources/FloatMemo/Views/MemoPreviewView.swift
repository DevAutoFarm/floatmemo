import SwiftUI
import MarkdownUI

struct MemoPreviewView: View {
    let content: String

    var body: some View {
        ScrollView {
            if content.isEmpty {
                Text("No content")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
            } else {
                Markdown(content)
                    .markdownTheme(.floatMemo)
                    .textSelection(.enabled)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
