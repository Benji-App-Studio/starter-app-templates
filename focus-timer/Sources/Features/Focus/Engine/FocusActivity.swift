import ActivityKit
import Foundation

/// Keeps the Lock Screen and Dynamic Island timer in step with the engine: one activity while a
/// session or break runs, none otherwise. People turn it off for the app in iOS Settings.
enum FocusActivity {
    /// Changes run one after another, so an update never lands after the end.
    private static var last: Task<Void, Never>?

    static func sync(_ session: TimerSession?, name: String, look: String, keepsBaking: Bool) {
        let state = session.map {
            FocusActivityAttributes.ContentState(
                isBreak: $0.phase == .rest,
                startedAt: $0.startedAt,
                endsAt: $0.endsAt,
                heldAt: $0.pausedAt == nil ? nil : $0.left(at: .now),
                keepsBaking: keepsBaking && $0.phase == .focus,
                tag: $0.tag,
                look: look
            )
        }
        let previous = last
        last = Task {
            await previous?.value
            await apply(state, name: name)
        }
    }

    private static func apply(_ state: FocusActivityAttributes.ContentState?, name: String) async {
        let running = Activity<FocusActivityAttributes>.activities
        guard let state else {
            for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
            return
        }
        // Past its end the activity goes stale, and the widget says the batch is ready.
        let content = ActivityContent(state: state, staleDate: state.heldAt == nil ? state.endsAt : nil)
        if let activity = running.first {
            if activity.content.state != state { await activity.update(content) }
        } else if ActivityAuthorizationInfo().areActivitiesEnabled {
            _ = try? Activity.request(attributes: FocusActivityAttributes(petName: name), content: content)
        }
    }
}
