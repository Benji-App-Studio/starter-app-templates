import SwiftUI

/// A 0 to 1 slider in ink: a sage fill and the timer's coral knob.
struct InkSlider: View {
    @Binding var value: Double
    let label: String

    var body: some View {
        GeometryReader { proxy in
            let travel = proxy.size.width - Theme.Size.slider
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.creamDeep)
                    .overlay(alignment: .leading) {
                        Capsule().fill(Theme.sage).frame(width: Theme.Size.slider + travel * value)
                    }
                    .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                    .frame(height: Theme.Size.slider * 0.6)
                Circle().fill(Theme.coral)
                    .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                    .frame(width: Theme.Size.slider, height: Theme.Size.slider)
                    .offset(x: travel * value)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                value = min(max((drag.location.x - Theme.Size.slider / 2) / travel, 0), 1)
            })
        }
        .frame(height: Theme.Size.hit)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue("\(Int(value * 100)) percent")
        .accessibilityAdjustableAction { direction in
            value = min(max(value + (direction == .increment ? 0.1 : -0.1), 0), 1)
        }
    }
}
