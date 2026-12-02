import SwiftUI

/// The top of the Focus tab. Idle: today against its plan, the streak and today's session slots.
/// In a session: what is running and its label, centred over the dial. Both fit one height so the
/// dial never moves when a session starts.
struct FocusHeader: View {
    let state: TimerState
    let today: DailyTotal
    let goal: Int
    let focusMinutes: Int
    let streak: Int

    var body: some View {
        ZStack {
            switch state {
            case .idle:
                TodayLine(today: today, goal: goal, focusMinutes: focusMinutes, streak: streak)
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
