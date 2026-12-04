import SwiftUI

/// Pro tour page three: a phone showing the plan the onboarding built from the user's answers.
struct ProPlanArt: View {
    let split: String
    let minutes: Int
    let level: String
    let daysPerWeek: Int

    var body: some View {
        ProPhoneFrame {
            row("Split", split)
            row("Duration", "\(minutes) min")
            row("Level", level.capitalized)
            row("Days", "\(daysPerWeek) a week")
        }
        .accessibilityElement(children: .combine)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(label)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
            Spacer(minLength: Theme.Spacing.xs)
            Text(value)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.chip)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.tapTarget)
        .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.table))
    }
}
