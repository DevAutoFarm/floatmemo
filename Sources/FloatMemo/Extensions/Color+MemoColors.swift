import SwiftUI

extension Color {
    static func memoBackground(for memoColor: MemoColor, colorScheme: ColorScheme) -> Color {
        memoColor.tintColor(for: colorScheme)
    }

    static func memoTint(for memoColor: MemoColor, colorScheme: ColorScheme) -> Color {
        memoColor.tintColor(for: colorScheme).opacity(0.25)
    }
}
