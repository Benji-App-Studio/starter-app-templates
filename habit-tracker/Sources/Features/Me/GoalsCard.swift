import SwiftUI

/// The goals picked in onboarding, with a line on how to start. Hidden when the quiz was skipped.
struct GoalsCard: View {
    let answers: [String: String]

    var body: some View {
        let goals = OnboardingInsights.goals(answers)
        if !goals.isEmpty {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("My goals").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                FlowLayout {
                    ForEach(goals, id: \.self) { goal in
                        Label(goal, systemImage: "target")
                            .font(Theme.Typeface.captionStrong)
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(Theme.accentTint, in: .capsule)
                    }
                }
                Text(OnboardingInsights.tip(answers))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .card()
            .accessibilityElement(children: .combine)
        }
    }
}
