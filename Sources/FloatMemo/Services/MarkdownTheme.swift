import SwiftUI
import MarkdownUI

extension Theme {
    static var floatMemo: Theme {
        .gitHub
            .text {
                ForegroundColor(.primary)
                FontSize(14)
            }
            .code {
                FontFamilyVariant(.monospaced)
                FontSize(.em(0.85))
                BackgroundColor(.secondary.opacity(0.1))
            }
            .codeBlock { configuration in
                HighlightedCodeBlock(code: configuration.content, language: configuration.language)
                    .frame(minHeight: 30, maxHeight: 300)
                    .padding(4)
                    .background(Color.secondary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .padding(.vertical, 4)
            }
            .heading1 { configuration in
                configuration.label
                    .markdownTextStyle {
                        FontWeight(.bold)
                        FontSize(24)
                    }
                    .padding(.bottom, 4)
            }
            .heading2 { configuration in
                configuration.label
                    .markdownTextStyle {
                        FontWeight(.bold)
                        FontSize(20)
                    }
                    .padding(.bottom, 2)
            }
            .heading3 { configuration in
                configuration.label
                    .markdownTextStyle {
                        FontWeight(.semibold)
                        FontSize(17)
                    }
            }
            .blockquote { configuration in
                configuration.label
                    .padding(.leading, 12)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(Color.secondary.opacity(0.3))
                            .frame(width: 3)
                    }
                    .markdownTextStyle {
                        ForegroundColor(.secondary)
                    }
            }
    }
}
