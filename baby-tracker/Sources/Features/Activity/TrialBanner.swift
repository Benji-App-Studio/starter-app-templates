import SwiftUI

/// The apricot card on top of Activity: days left in the trial, or that it has ended.
struct TrialBanner: View {
    @Environment(AppModel.self) private var model
    let open: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !model.entitled, model.trialStartedAt != nil {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: model.isTrialActive ? "timer" : "lock")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.apricot)
                        .accessibilityHidden(true)
                    Text(model.isTrialActive
                         ? "\(model.trialDaysLeft) \(model.trialDaysLeft == 1 ? "day" : "days") left in your free trial"
                         : "Your free trial has ended")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .contentTransition(.numericText(value: Double(model.trialDaysLeft)))
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    if !typeSize.isAccessibilitySize {
                        Text(model.isTrialActive ? "Details" : "Subscribe")
                            .font(Theme.Typeface.caption.weight(.medium))
                    }
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(minHeight: Theme.Size.minTap)
                .background(Theme.apricotSoft, in: .rect(cornerRadius: Theme.Radius.card))
                .contentShape(.rect(cornerRadius: Theme.Radius.card))
            }
            .buttonStyle(PressStyle())
        }
    }
}
