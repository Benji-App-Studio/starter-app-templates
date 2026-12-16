import SwiftUI

/// A big centered value between − and + buttons. Buttons disable at the ends of the range.
struct ValueStepper: View {
    let value: String
    let unit: String
    /// A small line above the value, like "BMI 24.3".
    var caption: String?
    let canDecrease: Bool
    let canIncrease: Bool
    let decrease: () -> Void
    let increase: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            button("minus", label: "Decrease", enabled: canDecrease, action: decrease)
            VStack(spacing: Theme.Spacing.xxs) {
                if let caption {
                    Text(caption)
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
                Text(value)
                    .font(Theme.Typeface.display)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(unit)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            button("plus", label: "Increase", enabled: canIncrease, action: increase)
        }
    }

    private func button(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .dynamicTypeSize(...Theme.TypeCap.glyph)
                .frame(width: Theme.Size.stepperButton, height: Theme.Size.stepperButton)
                .foregroundStyle(enabled ? Theme.accent : Theme.muted)
                .background(enabled ? Theme.accentSoft : Theme.raised, in: .circle)
        }
        .buttonStyle(PressStyle())
        .disabled(!enabled)
        .accessibilityLabel(label)
    }
}
