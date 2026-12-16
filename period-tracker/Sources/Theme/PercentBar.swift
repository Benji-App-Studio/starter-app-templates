import SwiftUI

/// A tall rounded bar whose pink fill carries its own percentage in white, as on the "building
/// your plan" loader. The number rides at the fill's leading edge and stays inside it.
struct PercentBar: View {
    let percent: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let fraction = Double(min(max(percent, 0), 100)) / 100
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.track)
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: max(Theme.Size.percentBarMinFill, proxy.size.width * fraction))
                    .overlay(alignment: .trailing) {
                        Text("\(percent)%")
                            .font(Theme.Typeface.caption.weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(Theme.onAccent)
                            .contentTransition(.numericText(value: Double(percent)))
                            .padding(.trailing, Theme.Spacing.sm)
                    }
            }
        }
        .frame(height: Theme.Size.percentBar)
        .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: percent)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue("\(percent) percent")
    }
}
