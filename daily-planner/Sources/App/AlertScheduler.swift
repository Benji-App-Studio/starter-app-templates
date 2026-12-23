import SwiftData
import SwiftUI

/// Invisible. Rebuilds the pending task alerts after any task change, when the app comes forward,
/// and when alerts are switched on or off.
struct AlertScheduler: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Query private var tasks: [PlannerTask]

    var body: some View {
        Color.clear
            .task(id: model.alertsEnabled) { await reschedule() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Task { await reschedule() } }
            }
            .onReceive(NotificationCenter.default.publisher(for: .tasksChanged)) { _ in
                Task { await reschedule() }
            }
            .accessibilityHidden(true)
    }

    private func reschedule() async {
        await Reminders.reschedule(tasks: tasks, enabled: model.alertsEnabled)
    }
}
