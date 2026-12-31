import SwiftData
import SwiftUI

/// Keeps the planned reminders right while the app is open: after a class, a change of your program or
/// your time, a new scheduled class, and each time you come back to the app.
struct ReminderPlanner: ViewModifier {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.now) private var now
    @Query(sort: \ClassSession.startedAt, order: .reverse) private var sessions: [ClassSession]
    @Query(sort: \ScheduledClass.date) private var scheduled: [ScheduledClass]

    private struct Moment: Hashable {
        let plan: ReminderPlan
        let day: Date
        let isActive: Bool
    }

    private var plan: ReminderPlan {
        var plan = ReminderPlan(
            dailyAt: model.reminderOn ? model.reminderMinutes : nil,
            hasStretchedToday: sessions.first.map { Calendar.current.isDate($0.startedAt, inSameDayAs: now) } ?? false,
            classes: scheduled.filter { $0.remind && $0.date > now }.compactMap { item in
                Catalog.stretchClass(item.classID).map { .init(id: item.id.uuidString, title: $0.title, date: item.date) }
            }
        )
        // The class of the day it comes, which can be tomorrow, not the class Home offers now.
        plan.next = plan.firstDaily(now: now)
            .flatMap { TodayPlan(program: model.activeProgram, sessions: sessions, now: $0) }
            .map(text)
        return plan
    }

    func body(content: Content) -> some View {
        content.task(id: Moment(plan: plan, day: Calendar.current.startOfDay(for: now), isActive: scenePhase == .active)) {
            guard scenePhase == .active else { return }
            // Several changes at once plan only one time.
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            await Reminders.apply(plan)
        }
    }

    private func text(for offer: TodayPlan) -> String {
        let length = "\(offer.item.title), \(offer.item.minutes(at: model.level)) min."
        guard let program = offer.program, let day = offer.day else { return length }
        return "\(length) Day \(day) of \(program.title)."
    }
}
