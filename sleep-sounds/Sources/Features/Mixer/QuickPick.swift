import SwiftUI

/// One quick timer choice under the dial.
struct QuickPick: View {
    let minutes: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(minutes.map { "\($0) min" } ?? "Off")
                .font(Theme.Typeface.callout)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, Theme.Spacing.xs)
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .background(isSelected ? Theme.accent : Theme.surfaceRaised, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel(minutes.map { "\($0) minutes" } ?? "Timer off")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
