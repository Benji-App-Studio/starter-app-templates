import SwiftUI

/// A thin track with evenly spaced stop dots and a round thumb that snaps to a stop. Filled in
/// `tint` up to the thumb. Drag anywhere on it, or tap a stop; VoiceOver adjusts it one stop at a time.
struct StopSlider: View {
    @Binding var value: Int
    let stops: Int
    var tint: Color = Theme.accent
    let label: String
    let valueText: String

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let step = width / CGFloat(max(stops - 1, 1))
            let x = CGFloat(value) * step
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.fill).frame(height: Theme.Size.track)
                Capsule().fill(tint).frame(width: x, height: Theme.Size.track)
                ForEach(0..<stops, id: \.self) { index in
                    Circle()
                        .fill(index <= value ? tint : Theme.secondary.opacity(0.35))
                        .frame(width: Theme.Size.stopDot, height: Theme.Size.stopDot)
                        .offset(x: CGFloat(index) * step - Theme.Size.stopDot / 2)
                }
                Circle()
                    .fill(tint)
                    .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                    .overlay(Circle().stroke(Theme.card, lineWidth: 3))
                    .shadow(color: tint.opacity(0.45), radius: 6)
                    .offset(x: x - Theme.Size.thumb / 2)
            }
            .frame(height: Theme.Size.tapTarget)
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { drag in
                    let index = Int((drag.location.x / step).rounded())
                    value = min(max(index, 0), stops - 1)
                }
            )
        }
        .frame(height: Theme.Size.tapTarget)
        .padding(.horizontal, Theme.Size.thumb / 2)
        .animation(Motion.quick, value: value)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue(valueText)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value = min(value + 1, stops - 1)
            case .decrement: value = max(value - 1, 0)
            @unknown default: break
            }
        }
    }
}
