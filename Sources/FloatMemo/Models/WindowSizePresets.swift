import Foundation

enum WindowSizePreset: String, CaseIterable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"

    var size: CGSize {
        switch self {
        case .small: return AppConstants.Window.smallSize
        case .medium: return AppConstants.Window.mediumSize
        case .large: return AppConstants.Window.largeSize
        }
    }

    var icon: String {
        switch self {
        case .small: return "rectangle.compress.vertical"
        case .medium: return "rectangle"
        case .large: return "rectangle.expand.vertical"
        }
    }
}
