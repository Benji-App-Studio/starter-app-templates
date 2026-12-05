import SwiftData
import SwiftUI

/// The streak moment: the count beside the growing marigold, this week's dots, and a small
/// commitment. Shown the first day, and again when a commitment is kept.
struct StreakSheet: View {
    @Environment(FeedSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @Query private var days: [PracticeDay]

    private var streak: Int { max(Streaks.current(days), 1) }
    private var keptGoal: Bool { settings.state.streakGoal > 0 && streak >= settings.state.streakGoal }
    private var nextGoal: Int { Streaks.nextGoal(after: keptGoal ? streak : 0) }

    private var title: String {
        if keptGoal { return "You kept your \(settings.state.streakGoal) days" }
        return streak == 1 ? "A new daily habit" : "\(streak) days in a row"
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            SheetHeader(title: "", leading: .close { dismiss() })
                .frame(height: Theme.Size.tapTarget)
            HStack(alignment: .bottom, spacing: Theme.Spacing.md) {
                Image("art-stem")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 190)
                    .accessibilityHidden(true)
                Text("\(streak)")
                    .font(.system(size: 110, weight: .semibold, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(streak)))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .accessibilityLabel("\(streak) day streak")
            }
            .frame(maxHeight: .infinity)
            StepHeading(title: title, subtitle: "A few lines a day turns kind words into a habit that stays.")
            VStack(spacing: Theme.Spacing.sm) {
                StreakWeekRow(week: Streaks.week(days))
                Text(Streaks.doneToday(days) ? "Come back tomorrow to keep your streak" : "Read \(PracticeDay.linesForADay) lines today to keep your streak")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            PrimaryButton(title: "I commit to \(nextGoal) days") {
                settings.state.streakGoal = nextGoal
                dismiss()
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.md)
        .background(Backdrop())
        .presentationDragIndicator(.visible)
        .onDisappear { settings.state.streakIntroSeen = true }
    }
}
