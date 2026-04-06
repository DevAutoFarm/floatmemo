import Foundation
import CoreGraphics

enum AppConstants {
    static let bundleID = "io.github.floatmemo.FloatMemo"

    enum Window {
        static let defaultWidth: CGFloat = 320
        static let defaultHeight: CGFloat = 420
        static let minWidth: CGFloat = 200
        static let minHeight: CGFloat = 150
        static let smallSize = CGSize(width: 250, height: 300)
        static let mediumSize = CGSize(width: 380, height: 480)
        static let largeSize = CGSize(width: 520, height: 680)
        static let titleBarHeight: CGFloat = 36
    }

    enum Defaults {
        static let opacity: Double = 0.95
        static let fontSize: Int = 14
        static let color: String = MemoColor.yellow.rawValue
        static let spaceBehavior: String = SpaceBehavior.allSpaces.rawValue
    }

    enum AutoSave {
        static let debounceMilliseconds: Int = 500
    }
}
