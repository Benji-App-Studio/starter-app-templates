import SwiftUI

/// The short slider above the swatches: slide left for a lighter tint of the picked color, right
/// for a darker shade. The middle is the color itself.
struct ShadeSlider: View {
    let base: Paint
    @Binding var position: Double

    private let trackWidth: CGFloat = 168
    private let knob: CGFloat = 26

    var body: some View {
        Capsule()
            .fill(LinearGradient(
                colors: [base.shaded(0).color, base.color, base.shaded(1).color],
                startPoint: .leading,
                endPoint: .trailing
            ))
            .frame(width: trackWidth, height: 6)
            .overlay(alignment: .leading) {
                Circle()
                    .fill(base.shaded(position).color)
                    .frame(width: knob, height: knob)
                    .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                    .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
                    .offset(x: position * (trackWidth - knob))
            }
            .frame(width: trackWidth, height: Theme.Size.tap)
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        position = min(max((value.location.x - knob / 2) / (trackWidth - knob), 0), 1)
                    }
            )
            .accessibilityElement()
            .accessibilityLabel("Shade")
            .accessibilityValue(position < 0.45 ? "Lighter" : position > 0.55 ? "Darker" : "As picked")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: position = min(position + 0.1, 1)
                case .decrement: position = max(position - 0.1, 0)
                @unknown default: break
                }
            }
    }
}
