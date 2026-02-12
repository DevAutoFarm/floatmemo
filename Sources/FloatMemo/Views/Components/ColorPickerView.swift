import SwiftUI

struct ColorPickerView: View {
    let selectedColor: MemoColor
    let onSelect: (MemoColor) -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            ForEach(MemoColor.allCases, id: \.rawValue) { color in
                ZStack {
                    Circle()
                        .fill(color.tintColor(for: colorScheme))
                        .frame(width: 24, height: 24)

                    if color == selectedColor {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .onTapGesture { onSelect(color) }
                .accessibilityLabel("\(color.rawValue) color")
                .accessibilityAddTraits(color == selectedColor ? .isSelected : [])
            }
        }
    }
}
