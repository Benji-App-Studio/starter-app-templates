import SwiftUI

/// A value in the plan card with minus and plus keys, beside the title where it fits and under it on
/// narrow phones or large text. For VoiceOver the row is one adjustable element ("Focus length,
/// 25 minutes"; swipe up or down).
struct PlanStepperRow: View {
    let title: String
    var detail: String?
    let value: String
    let spokenValue: String
    let canDecrease: Bool
    let canIncrease: Bool
    let onDecrease: () -> Void
    let onIncrease: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    titleText
                    Spacer(minLength: 0)
                    keys
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    titleText
                    keys
                }
            }
            if let detail {
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(spokenValue)
        .accessibilityHint(detail ?? "")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if canIncrease { onIncrease() }
            case .decrement: if canDecrease { onDecrease() }
            @unknown default: break
            }
        }
    }

    private var titleText: some View {
        Text(title)
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
    }

    private var keys: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            StepButton(title: "Less", systemImage: "minus", isEnabled: canDecrease, action: onDecrease)
            Text(value)
                .font(Theme.Typeface.body.weight(.medium))
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .lineLimit(1)
                .frame(minWidth: Theme.Size.stepValue)
            StepButton(title: "More", systemImage: "plus", isEnabled: canIncrease, action: onIncrease)
        }
        .fixedSize()
    }
}
