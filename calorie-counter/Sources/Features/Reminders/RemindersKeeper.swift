import SwiftData
import SwiftUI

/// Has no look of its own. Keeps what iOS has waiting equal to the settings and today's log.
struct RemindersKeeper: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Query private var logs: [FoodLog]

    init(today: Int) {
        _logs = Query(filter: #Predicate { $0.day == today })
    }

    private var plan: ReminderPlan {
        let ends = model.fastStart.map { $0.addingTimeInterval(Double(model.fastingHours) * 3600) }
        return ReminderPlan(reminders: model.reminders, done: Set(logs.map(\.meal)), fastEnds: model.fastingEnabled ? ends : nil)
    }

    var body: some View {
        Color.clear
            .accessibilityHidden(true)
            .onChange(of: plan, initial: true) { _, plan in Reminders.apply(plan) }
            .onChange(of: scenePhase) { _, phase in if phase == .active { Reminders.apply(plan) } }
    }
}
