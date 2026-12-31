import SwiftUI

/// "You have N days left in your free trial": when it ends, what read-only means, and the way to subscribe.
struct TrialDetailsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showsPlans = false

    /// "Ends Wed, Dec 23 at 1:03 PM": a full date, so a trial that ends on the same weekday next week
    /// never reads as today.
    private var endText: String {
        guard let end = model.trialEndsAt else { return "" }
        return "Ends \(end.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())) at \(Format.time(end))"
    }

    private var daysLeftText: String {
        "\(model.trialDaysLeft) \(model.trialDaysLeft == 1 ? "day" : "days") left"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(model.isTrialActive ? "\(daysLeftText) in your free trial" : TrialConfig.endedTitle)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(model.isTrialActive ? TrialConfig.activeMessage : TrialConfig.endedMessage)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .lineSpacing(3)
                }
                if model.isTrialActive {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        TrialProgress(daysLeft: model.trialDaysLeft)
                        Text(endText)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .monospacedDigit()
                    }
                    TrialEndsCard()
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(TrialConfig.keepTitle)
                        .font(Theme.Typeface.cardTitle)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.xxs)
                        .accessibilityAddTraits(.isHeader)
                    FormGroup {
                        ForEach(PaywallConfig.benefits) { BenefitRow(benefit: $0) }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "See the plans", fill: Theme.apricot, foreground: Theme.onApricot) { showsPlans = true }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background, ignoresSafeAreaEdges: .bottom)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .sheet(isPresented: $showsPlans) { PlansView() }
        // After a purchase this page is out of date ("7 days left"), so it closes.
        .onChange(of: model.entitled) { _, entitled in
            if entitled { dismiss() }
        }
    }
}
