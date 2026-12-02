import SwiftUI

/// The top of the Focus tab. Idle: today's goal dots and the streak. In a session: what is running
/// and its label, centred over the dial.
struct FocusHeader: View {
    let state: TimerState
    let today: DailyTotal
    let goal: Int
    let streak: Int

    var body: some View {
        ZStack {
            switch state {
            case .idle:
                TodayLine(today: today, goal: goal, streak: streak)
                    .transition(.opacity)
            case .running(let active, _, _), .paused(let active, _):
                SessionTitle(
                    title: active.phase == .focus ? "Focus" : "Break",
                    label: active.label,
                    tint: active.phase == .focus ? Theme.accent : Theme.breakTone
                )
                .transition(.opacity)
            case .done(let label, _, _):
                SessionTitle(title: "Session saved", label: label, tint: Theme.breakTone)
                    .transition(.opacity)
            }
        }
        .frame(minHeight: Theme.Size.primaryButton)
    }
}
