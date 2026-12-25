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
                    Text(model.isTrialActive ? "FREE TRIAL" : "TRIAL ENDED")
                        .font(Theme.Typeface.micro.weight(.semibold))
                        .kerning(1.2)
                        .foregroundStyle(Theme.apricot)
                    Text(model.isTrialActive ? "You have \(daysLeftText) in your free trial" : TrialConfig.endedTitle)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(model.isTrialActive ? TrialConfig.activeMessage : TrialConfig.endedMessage)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .lineSpacing(3)
                }

                if model.isTrialActive {
                    VStack(spacing: Theme.Spacing.xs) {
                        ViewThatFits(in: .horizontal) {
                            HStack {
                                Text(endText).foregroundStyle(Theme.ink)
                                Spacer(minLength: Theme.Spacing.sm)
                                Text(daysLeftText).foregroundStyle(Theme.apricot)
                            }
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(endText).foregroundStyle(Theme.ink)
                                Text(daysLeftText).foregroundStyle(Theme.apricot)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .monospacedDigit()
                        TrialProgress(daysLeft: model.trialDaysLeft)
                    }
                    TrialEndsCard()
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(TrialConfig.keepTitle)
                        .font(Theme.Typeface.cardTitle)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(TrialConfig.keep, id: \.self) { line in
                        IconLine(text: line) { TrialCheck() }
                            .font(Theme.Typeface.body)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "See subscription options", fill: Theme.apricot, foreground: Theme.onApricot, showsChevron: true) { showsPlans = true }
                Text(TrialConfig.optionsNote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.sm)
            .background(Theme.background)
            .overlay(alignment: .top) { Rectangle().fill(Theme.hairline).frame(height: 1) }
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
