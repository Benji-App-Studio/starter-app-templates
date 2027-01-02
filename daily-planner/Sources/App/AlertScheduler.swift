import SwiftData
import SwiftUI

/// Invisible. Follows the clock, keeps every row on its calendar day, and rebuilds the alerts after
/// any change, on return, and when alerts are switched on or off.
struct AlertScheduler: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Color.clear
            .task(id: model.alertsEnabled) { await reschedule() }
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                DayKeeper.align(context)
                model.tick()
                await reschedule()
                while !Task.isCancelled {
                    // Wake up just after the next full minute.
                    let second = Calendar.current.component(.second, from: .now)
                    try? await Task.sleep(for: .seconds(60 - second))
                    guard !Task.isCancelled else { return }
                    model.tick()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .tasksChanged)) { _ in
                Task { await reschedule() }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                DayKeeper.align(context)
                model.tick()
                Task { await reschedule() }
            }
            .accessibilityHidden(true)
    }

    private func reschedule() async {
        let tasks = (try? context.fetch(FetchDescriptor<PlannerTask>())) ?? []
        await Reminders.reschedule(tasks: tasks, enabled: model.alertsEnabled)
    }
}
