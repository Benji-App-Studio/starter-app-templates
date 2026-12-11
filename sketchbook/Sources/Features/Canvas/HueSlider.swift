import SwiftUI

/// A rainbow bar with a thumb; drag or tap to set the hue.
struct HueSlider: View {
    @Binding var hue: Double

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(LinearGradient(
                        colors: stride(from: 0.0, through: 1.0, by: 0.1).map { Color(hue: $0, saturation: 1, brightness: 1) },
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(height: 22)
                Circle()
                    .fill(Color(hue: hue, saturation: 1, brightness: 1))
                    .frame(width: 30, height: 30)
                    .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
                    .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
                    .offset(x: hue * (width - 30))
            }
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                hue = min(max(value.location.x / width, 0), 1)
            })
        }
        .accessibilityElement()
        .accessibilityLabel("Hue")
        .accessibilityValue("\(Int(hue * 360)) degrees")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: hue = min(hue + 1 / 36, 1)
            case .decrement: hue = max(hue - 1 / 36, 0)
            @unknown default: break
            }
        }
    }
}
