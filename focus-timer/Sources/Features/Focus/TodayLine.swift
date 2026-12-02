import SwiftUI

/// The top of an idle Focus screen: "Today", where the day stands against its plan, and the streak;
/// under them today's sessions as small dials, open ones dashed. With nothing done yet it prints the
/// plan in full ("1h 40m planned"), so a new day already shows its shape. The goal is met by
/// sessions, as in History and Settings.
struct TodayLine: View {
    let today: DailyTotal
    let goal: Int
    /// The dial's current length; the day's plan is the goal times this.
    let focusMinutes: Int
    let streak: Int

    private var planned: Int { goal * focusMinutes }
    private var isMet: Bool { today.sessions >= goal && goal > 0 }

    private var progress: String {
        if isMet { return "Goal met, \(TimeFormat.minutes(today.minutes))" }
        if today.sessions == 0 { return "\(TimeFormat.minutes(planned)) planned" }
        return "\(TimeFormat.minutes(today.minutes)) so far, \(goal - today.sessions) to go"
    }

    private var spokenProgress: String {
        let sessions = "\(today.sessions) of \(goal) sessions, \(TimeFormat.minutes(today.minutes))"
        if isMet { return "Goal met, \(sessions)" }
        return today.sessions == 0 ? "\(sessions), \(progress)" : sessions
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            AdaptiveStack(columnSpacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text("Today")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(progress)
                        .font(Theme.Typeface.caption.weight(isMet ? .medium : .regular))
                        .foregroundStyle(isMet ? Theme.breakTone : Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Typeface.captionFit)
                        .numericTransition(Double(today.minutes))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Today")
                .accessibilityValue(spokenProgress)

                Label(streak == 1 ? "1 day" : "\(streak) days", systemImage: "flame")
                    .font(Theme.Typeface.subheadline.weight(.medium))
                    .monospacedDigit()
                    .foregroundStyle(streak > 0 ? Theme.accent : Theme.secondary)
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityLabel(streak == 1 ? "Streak, 1 day" : "Streak, \(streak) days")
            }
            TodaySlots(lengths: today.lengths, goal: goal)
        }
    }
}
