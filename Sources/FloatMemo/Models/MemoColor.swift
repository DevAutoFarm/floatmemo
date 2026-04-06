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
        case .yellow: return Color(red: 0.780, green: 0.580, blue: 0.220)
        case .blue: return Color(red: 0.180, green: 0.400, blue: 0.620)
        case .green: return Color(red: 0.220, green: 0.440, blue: 0.250)
        case .pink: return Color(red: 0.560, green: 0.180, blue: 0.320)
        case .purple: return Color(red: 0.380, green: 0.200, blue: 0.500)
        case .orange: return Color(red: 0.720, green: 0.340, blue: 0.100)
        case .gray: return Color(red: 0.280, green: 0.280, blue: 0.280)
        case .white: return Color(red: 0.220, green: 0.220, blue: 0.220)
        }
    }

    func tintColor(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? darkColor : lightColor
    }
}
