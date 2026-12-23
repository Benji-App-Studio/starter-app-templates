import SwiftUI

/// Saturation left to right, brightness bottom to top, for the current hue.
struct SaturationBrightnessPad: View {
    let hue: Double
    @Binding var saturation: Double
    @Binding var brightness: Double

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .fill(LinearGradient(colors: [.white, Color(hue: hue, saturation: 1, brightness: 1)], startPoint: .leading, endPoint: .trailing))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .fill(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
                    }
                Circle()
                    .strokeBorder(.white, lineWidth: 3)
                    .frame(width: 26, height: 26)
                    .shadow(color: .black.opacity(0.3), radius: 2)
                    .offset(x: saturation * size.width - 13, y: (1 - brightness) * size.height - 13)
            }
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                saturation = min(max(value.location.x / size.width, 0), 1)
                brightness = 1 - min(max(value.location.y / size.height, 0), 1)
            })
        }
        .accessibilityElement()
        .accessibilityLabel("Shade")
        .accessibilityValue("Saturation \(Int(saturation * 100)) percent, brightness \(Int(brightness * 100)) percent")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: brightness = min(brightness + 0.05, 1)
            case .decrement: brightness = max(brightness - 0.05, 0)
            @unknown default: break
            }
        }
    }
}
