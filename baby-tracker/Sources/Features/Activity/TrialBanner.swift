import SwiftUI

/// The full-width apricot strip pinned above Activity: days left in the trial, or that it has ended.
struct TrialBanner: View {
    @Environment(AppModel.self) private var model
    let open: () -> Void

    var body: some View {
        if !model.entitled, model.trialStartedAt != nil {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: model.isTrialActive ? "timer" : "lock")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.apricot)
                    Text(model.isTrialActive
                         ? "\(model.trialDaysLeft) \(model.trialDaysLeft == 1 ? "day" : "days") left in your free trial"
                         : "Your free trial has ended")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText(value: Double(model.trialDaysLeft)))
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(model.isTrialActive ? "Details" : "Subscribe")
                        .font(Theme.Typeface.caption.weight(.medium))
                        .foregroundStyle(Theme.ink)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
                .background(Theme.apricotSoft)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .transition(.opacity)
        }
    }
}
