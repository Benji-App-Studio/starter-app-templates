import SwiftUI

/// "You have N days left in your free trial": when it ends, what read-only means, and the way to subscribe.
struct TrialDetailsView: View {
    @Environment(AppModel.self) private var model
    @State private var showsPlans = false

    private var endText: String {
        guard let end = model.trialEndsAt else { return "" }
        return "Ends \(end.formatted(.dateTime.weekday(.wide))) at \(Format.time(end))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(model.isTrialActive ? "FREE TRIAL" : "TRIAL ENDED")
                        .font(Theme.Typeface.micro.weight(.bold))
                        .kerning(1)
                        .foregroundStyle(Theme.apricot)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.apricotSoft, in: .capsule)
                    Text(model.isTrialActive
                         ? "You have \(model.trialDaysLeft) \(model.trialDaysLeft == 1 ? "day" : "days") left in your free trial"
                         : TrialConfig.endedTitle)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(model.isTrialActive ? "You have full access to everything Nestling offers." : TrialConfig.endedMessage)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                    if model.isTrialActive {
                        Text(endText)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                }

                if model.isTrialActive {
                    TrialProgress(daysLeft: model.trialDaysLeft)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(TrialConfig.readOnlyLine)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    Text(TrialConfig.keepTitle)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    ForEach(TrialConfig.keep, id: \.self) { line in
                        Label {
                            Text(line).foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.callout)
                    }
                }
                .padding(Theme.Spacing.lg)
                .cardSurface()
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "See subscription options", fill: Theme.apricot, foreground: Theme.onApricot) { showsPlans = true }
                Text(TrialConfig.optionsNote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .navigationTitle("Free trial")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsPlans) { PlansView() }
    }
}
