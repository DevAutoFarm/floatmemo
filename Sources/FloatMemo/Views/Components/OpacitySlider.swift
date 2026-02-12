import SwiftUI

struct OpacitySlider: View {
    @Binding var opacity: Double

    var body: some View {
        VStack(spacing: 4) {
            Text("Opacity: \(Int(opacity * 100))%")
                .font(.caption)
            Slider(value: $opacity, in: 0.2...1.0, step: 0.05)
                .frame(width: 150)
        }
    }
}
