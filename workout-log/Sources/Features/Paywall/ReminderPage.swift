import SwiftUI

/// Page two: when the trial-ending reminder should arrive. Two radio cards; tapping the picked one
/// keeps it picked.
struct ReminderPage: View {
    @Binding var daysBefore: Int

    var body: some View {
        CenteredScrollPage {
            VStack(spacing: Theme.Spacing.xl) {
                Text(PaywallConfig.reminderTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                TrialBell()
                    .padding(.vertical, Theme.Spacing.md)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(PaywallConfig.reminderQuestion)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    ForEach(PaywallConfig.reminderChoices, id: \.self) { days in
                        OptionCard(title: "\(days) days before", isSelected: daysBefore == days) {
                            daysBefore = days
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: daysBefore)
    }
}
