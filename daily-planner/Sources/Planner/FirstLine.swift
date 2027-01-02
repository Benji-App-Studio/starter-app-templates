import Foundation
import SwiftData

/// What the first run leaves behind: the two posts of every day and the first things on the line.
enum FirstLine {
    static func create(in context: ModelContext, today: Date, wake: Int, bed: Int,
                       picks: [TaskDraft], alerts: [TaskAlert]) {
        setPost(.rise, minute: wake, from: today, alerts: alerts, in: context)
        setPost(.windDown, minute: bed, from: today, alerts: alerts, in: context)
        for pick in picks {
            let task = pick.makeTask()
            task.alerts = alerts
            context.insert(task)
        }
        TaskActions.save(context)
    }

    /// Moves a post, or puts it up if it is missing.
    static func setPost(_ anchor: TaskAnchor, minute: Int, from day: Date, alerts: [TaskAlert]? = nil,
                        in context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<PlannerTask>())) ?? []
        if let post = all.first(where: { $0.anchor == anchor }) {
            post.startMinute = minute
            if let alerts { post.alerts = alerts }
            return
        }
        let isMorning = anchor == .rise
        let post = PlannerTask(title: isMorning ? "Good morning" : "Time for bed",
                               symbol: isMorning ? "sun.max.fill" : "moon.fill",
                               color: isMorning ? .butter : .indigo, day: day, startMinute: minute, duration: 0)
        post.repeatRule = .daily
        post.anchor = anchor
        // Only the start: "5 minutes before you get up" helps nobody.
        post.alerts = alerts ?? []
        context.insert(post)
    }
}
