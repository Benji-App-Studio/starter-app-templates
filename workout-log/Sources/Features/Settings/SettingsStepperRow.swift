import SwiftUI

/// A training setting set like a scoreboard figure: its name, the value large, what it does, and
/// − / + cells. One adjustable element for VoiceOver (swipe up or down to change it). Each step taps
/// out an increase or decrease haptic.
struct SettingsStepperRow: View {
    let title: String
    let value: String
    var unit: String?
    let detail: String
    let canDecrease: Bool
    let canIncrease: Bool
    let decrease: () -> Void
    let increase: () -> Void
    @State private var steps = 0
    @State private var rising = true

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                    Text(value)
                        .font(Theme.Typeface.numeralMedium)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    if let unit {
                        Text(unit)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: Theme.Spacing.xs) {
                StepCell(systemImage: "minus", isEnabled: canDecrease) { step(up: false) }
                StepCell(systemImage: "plus", isEnabled: canIncrease) { step(up: true) }
            }
            .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .animation(Motion.quick, value: value)
        .sensoryFeedback(trigger: steps) { _, _ in rising ? .increase : .decrease }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(value) \(unit ?? ""), \(detail)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if canIncrease { step(up: true) }
            case .decrement: if canDecrease { step(up: false) }
            @unknown default: break
            }
        }
    }

    private func step(up: Bool) {
        rising = up
        steps += 1
        if up { increase() } else { decrease() }
    }
}
