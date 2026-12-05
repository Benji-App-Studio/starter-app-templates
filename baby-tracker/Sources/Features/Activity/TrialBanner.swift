import SwiftUI

/// The apricot strip at the top of Activity: days left in the trial, or that it has ended.
struct TrialBanner: View {
    @Environment(AppModel.self) private var model
    let open: () -> Void

    var body: some View {
        if !model.entitled, model.trialStartedAt != nil {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: model.isTrialActive ? "gift" : "lock")
                    Text(model.isTrialActive
                         ? "\(model.trialDaysLeft) \(model.trialDaysLeft == 1 ? "day" : "days") left in your free trial"
                         : "Your free trial has ended")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .contentTransition(.numericText(value: Double(model.trialDaysLeft)))
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(model.isTrialActive ? "Details" : "Subscribe")
                        .font(Theme.Typeface.callout.weight(.bold))
                    Image(systemName: "chevron.right").font(.caption.weight(.bold))
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 46)
                .background(Theme.apricotSoft, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
            .transition(.opacity)
        }
    }
}
