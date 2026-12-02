import SwiftUI

/// The ring at the top of the pre-prompt, showing the moment the notification is about: the gold,
/// finished ring for the goal alert, the fasting window on a 24-hour dial for the start reminder.
/// With notifications off it rests empty with a crossed-out bell.
struct NotificationPromptArt: View {
    let kind: ReminderKind
    let isOff: Bool

    @Environment(FastingPreferences.self) private var preferences

    var body: some View {
        let plan = preferences.plan
        let isGoal = kind == .goalAlert
        FastingRing(
            tickCount: isGoal ? plan.fastHours : 24,
            arcStart: isGoal ? 0 : Double(preferences.startHour) / 24,
            arcLength: isOff ? 0 : (isGoal ? 1 : Double(plan.fastHours) / 24),
            reached: isGoal && !isOff,
            markerPosition: isGoal ? 0 : nil,
            stroke: Theme.Ring.compactStroke
        ) {
            Image(systemName: isOff ? "bell.slash" : (isGoal ? "bell.fill" : "moon.fill"))
                .font(Theme.Typeface.fact)
                .foregroundStyle(isOff ? Theme.muted : (isGoal ? Theme.gold : Theme.accent))
                .contentTransition(.opacity)
        }
        .accessibilityHidden(true)
    }
}
