import SwiftData
import SwiftUI

/// The bottom of the timer. Before a fast: the hold button and the goal-alert switch. During a
/// fast: End fast (the primary action once the goal is reached) and Edit start time. Both
/// states have the same height, so the ring above never resizes.
struct TimerFooter: View {
    @Environment(\.modelContext) private var context
    @Environment(FastingPreferences.self) private var preferences
    let active: Fast?
    let plan: FastingProtocol
    let onEditStart: () -> Void

    @State private var confirmsEarlyEnd = false
    @State private var showsDenied = false
    @State private var finishedFasts = 0

    var body: some View {
        ZStack {
            if let active {
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    RunningActions(
                        reached: active.isGoalReached(at: timeline.date),
                        onEnd: requestEnd,
                        onEditStart: onEditStart
                    )
                }
                .transition(.opacity)
            } else {
                VStack(spacing: Theme.Spacing.sm) {
                    HoldButton(title: "Hold to start a \(plan.fastHours)-hour fast", onCommit: start)
                    GoalAlertLine(isOn: preferences.endAlert, onTurnOn: turnOnAlert)
                }
                .transition(.opacity)
            }
        }
        .animation(Motion.step, value: active == nil)
        .sensoryFeedback(.success, trigger: finishedFasts)
        .alert("End the fast early?", isPresented: $confirmsEarlyEnd, presenting: active) { fast in
            Button("Keep going", role: .cancel) {}
            Button("End fast", role: .destructive) { end(fast) }
        } message: { fast in
            Text(earlyEndMessage(for: fast))
        }
        .notificationsDeniedAlert(isPresented: $showsDenied)
    }

    private func start() {
        Task { await FastActions.start(plan: plan, context: context, preferences: preferences) }
    }

    private func requestEnd() {
        guard let active else { return }
        if active.isGoalReached(at: .now) {
            end(active)
        } else {
            confirmsEarlyEnd = true
        }
    }

    private func end(_ fast: Fast) {
        FastActions.end(fast)
        finishedFasts += 1
    }

    private func turnOnAlert() {
        Task {
            if await !FastActions.setGoalAlert(true, active: active, preferences: preferences) {
                showsDenied = true
            }
        }
    }

    private func earlyEndMessage(for fast: Fast) -> String {
        let elapsed = fast.duration(at: .now)
        return "You are \(FastFormat.duration(elapsed)) in, \(FastFormat.duration(fast.goalInterval - elapsed)) short of \(fast.goalHours) hours. It is saved either way."
    }
}
