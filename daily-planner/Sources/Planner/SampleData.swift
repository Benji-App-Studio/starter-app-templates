import Foundation
import SwiftData

/// A believable week for screenshots and demos: anchors, a working day, a few repeats and an inbox.
/// Debug only, from Settings.
enum SampleData {
    static func load(into context: ModelContext, wake: Int, bed: Int) {
        let today = PlanDay.today
        func add(_ title: String, _ symbol: String, _ color: TaskColor, day: Int?, start: Int,
                 duration: Int, repeatRule: RepeatRule = .once, done: Bool = false,
                 subtasks: [String] = []) {
            let date = day.map { PlanDay.adding($0, to: today) }
            let task = PlannerTask(title: title, symbol: symbol, color: color, day: date,
                                   startMinute: start, duration: duration)
            task.repeatRule = repeatRule
            task.alerts = [.atStart]
            task.subtasks = subtasks.map { Subtask(title: $0) }
            if done { task.setDone(true, on: date) }
            context.insert(task)
        }
        let existing = (try? context.fetch(FetchDescriptor<PlannerTask>())) ?? []
        if !existing.contains(where: { $0.anchor == .rise }) {
            add("Rise and Shine", "alarm.fill", .apricot, day: 0, start: wake, duration: 0, repeatRule: .daily)
            add("Wind Down", "moon.fill", .indigo, day: 0, start: bed, duration: 0, repeatRule: .daily)
        }
        add("Morning run", "figure.run", .coral, day: 0, start: wake + 15, duration: 30, repeatRule: .weekly, done: true)
        add("Breakfast", "cup.and.saucer.fill", .butter, day: 0, start: wake + 60, duration: 30, done: true)
        add("Deep work: proposal", "laptopcomputer", .teal, day: 0, start: 9 * 60 + 30, duration: 120,
            subtasks: ["Outline", "First draft", "Send to Sam"])
        add("Lunch with Priya", "fork.knife", .sage, day: 0, start: 12 * 60 + 30, duration: 60)
        add("Answer emails", "envelope.fill", .plum, day: 0, start: 15 * 60, duration: 30)
        add("Groceries", "cart.fill", .apricot, day: 0, start: 18 * 60, duration: 45)
        add("Read a book", "book.fill", .indigo, day: 0, start: 21 * 60, duration: 45, repeatRule: .daily)
        add("Team standup", "person.2.fill", .teal, day: 1, start: 9 * 60 + 30, duration: 15)
        add("Dentist", "tooth.fill", .coral, day: 1, start: 14 * 60, duration: 60)
        add("Yoga class", "figure.yoga", .sage, day: 2, start: 18 * 60 + 30, duration: 60)
        add("Call Mom", "phone.fill", .butter, day: -1, start: 19 * 60, duration: 30, done: true)
        add("Book flights", "airplane", .teal, day: nil, start: 10 * 60, duration: 30)
        add("Renew passport", "doc.text.fill", .plum, day: nil, start: 10 * 60, duration: 15)
        add("Fix the bike", "bicycle", .coral, day: nil, start: 10 * 60, duration: 60)
        try? context.save()
    }
}
