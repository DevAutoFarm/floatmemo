import SwiftUI

enum MemoColor: String, CaseIterable, Codable {
    case yellow, blue, green, pink, purple, orange, gray, white

    var lightColor: Color {
        switch self {
        case .yellow: return Color(red: 1.0, green: 0.976, blue: 0.769)
        case .blue: return Color(red: 0.733, green: 0.871, blue: 0.984)
        case .green: return Color(red: 0.784, green: 0.902, blue: 0.788)
        case .pink: return Color(red: 0.973, green: 0.733, blue: 0.816)
        case .purple: return Color(red: 0.882, green: 0.745, blue: 0.906)
        case .orange: return Color(red: 1.0, green: 0.878, blue: 0.698)
        case .gray: return Color(red: 0.961, green: 0.961, blue: 0.961)
        case .white: return .white
        }
    }

    var darkColor: Color {
        switch self {
        case .yellow: return Color(red: 0.976, green: 0.659, blue: 0.145)
        case .blue: return Color(red: 0.082, green: 0.396, blue: 0.753)
        case .green: return Color(red: 0.180, green: 0.490, blue: 0.196)
        case .pink: return Color(red: 0.678, green: 0.078, blue: 0.341)
        case .purple: return Color(red: 0.416, green: 0.106, blue: 0.604)
        case .orange: return Color(red: 0.902, green: 0.318, blue: 0.0)
        case .gray: return Color(red: 0.259, green: 0.259, blue: 0.259)
        case .white: return Color(red: 0.188, green: 0.188, blue: 0.188)
        }
    }

    func tintColor(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? darkColor : lightColor
    }
}
