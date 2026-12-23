import SwiftUI

/// A challenge's page: the colour header with TELL FRIENDS, what it is, its rule, its benefits, and
/// START NOW floating at the bottom.
struct ChallengeDetailView: View {
    let challenge: Challenge
    let isRunning: Bool
    let otherRunning: Bool
    let onStart: () -> Void

    @Environment(Rewards.self) private var rewards
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let tint = Color(light: challenge.color, dark: challenge.color)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ChallengeHeader(challenge: challenge)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(challenge.intro)
                        .font(Theme.Typeface.title3.weight(.regular))
                        .foregroundStyle(Theme.secondary)
                    Label(challenge.rule.summary, systemImage: "checkmark.seal.fill")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(tint)
                    Text("Meet your hydration goal every day and keep the rule for 10 days in a row to win \(challenge.critter.name).")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                    Text("Benefits")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(tint)
                        .padding(.top, Theme.Spacing.md)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(challenge.benefits, id: \.self) { benefit in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            Image(systemName: benefit.symbol)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(tint)
                                .frame(width: Theme.Size.symbolColumn)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(benefit.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                                Text(benefit.text).font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Size.pillButtonLarge + Theme.Spacing.section)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(Theme.background)
        .overlay(alignment: .topTrailing) {
            CloseButton(fill: .white.opacity(0.25)) { dismiss() }.padding(Theme.Spacing.sm)
        }
        .safeAreaInset(edge: .bottom) {
            Group {
                if rewards.isFinished(challenge) {
                    Label("Completed", systemImage: "checkmark.circle.fill")
                        .font(Theme.Typeface.headline).foregroundStyle(Theme.mint)
                } else if isRunning {
                    Label("In progress", systemImage: "hourglass")
                        .font(Theme.Typeface.headline).foregroundStyle(tint)
                } else {
                    PillButton(title: otherRunning ? "SWITCH TO THIS ONE" : "START NOW",
                               height: Theme.Size.pillButtonLarge, font: Theme.Typeface.buttonLarge, action: onStart)
                        .frame(minWidth: Theme.Size.pillWidth + Theme.Spacing.section)
                }
            }
            .padding(.bottom, Theme.Spacing.sm)
        }
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
