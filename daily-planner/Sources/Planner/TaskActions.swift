import Foundation
import SwiftData

/// How much of a repeating task a change or a delete touches.
enum RepeatScope {
    case onlyThisDay, fromThisDay, everyDay
}

/// What can be taken back: the tasks as they were, and the ones that were made by the change.
struct Undo {
    var before: [TaskSnapshot] = []
    var created: [UUID] = []

    func run(in context: ModelContext) {
        for id in created {
            if let task = try? context.fetch(FetchDescriptor<PlannerTask>(predicate: #Predicate { $0.id == id })).first {
                context.delete(task)
            }
        }
        before.forEach { $0.restore(in: context) }
        TaskActions.save(context)
    }
}

/// The writes the screens share. Each saves and rebuilds the alerts.
enum TaskActions {
    /// Done or not done. Something in the basket also remembers the day it was done, for the shelf.
    static func toggleDone(_ task: PlannerTask, on day: Date?, today: Date, context: ModelContext) {
        let done = !task.isDone(on: day)
        if task.isInBasket {
            task.setDoneInBasket(done, today: today)
        } else {
            task.setDone(done, on: day)
        }
        save(context)
    }

    @discardableResult
    static func delete(_ task: PlannerTask, scope: RepeatScope = .everyDay, on day: Date? = nil,
                       context: ModelContext) -> Undo {
        let undo = Undo(before: [TaskSnapshot(task)])
        if task.repeatRule != .once, let day, scope != .everyDay {
            if scope == .onlyThisDay {
                task.skip(day)
            } else if task.dayKey >= PlanDay.key(day) {
                context.delete(task)
            } else {
                task.lastKey = PlanDay.key(PlanDay.adding(-1, to: day))
                task.completedKeys.removeAll { $0 > task.lastKey ?? "" }
            }
        } else {
            context.delete(task)
        }
        save(context)
        return undo
    }

    /// Saves an edited draft over a task. Returns the task that now holds the values.
    @discardableResult
    static func update(_ task: PlannerTask, with edited: TaskDraft, scope: RepeatScope, on day: Date,
                       context: ModelContext) -> PlannerTask {
        var draft = edited
        if task.repeatRule != .once { draft.tick(like: task.checklist(on: day)) }
        // "From the first day on" is all of it.
        let isAll = scope == .everyDay || scope == .fromThisDay && task.dayKey >= PlanDay.key(day)
        guard task.repeatRule != .once, !isAll else {
            draft.apply(to: task)
            save(context)
            return task
        }
        if scope == .onlyThisDay { draft.repeatRule = .once }
        let copy = draft.makeTask()
        context.insert(copy)
        if scope == .onlyThisDay {
            // Done stays done, unless it goes to another day.
            let stays = task.isDone(on: day) && copy.dayKey == PlanDay.key(day)
            task.skip(day)
            if stays { copy.setDone(true, on: day) }
        } else {
            task.handOver(to: copy, from: day)
            if copy.repeatRule != .once {
                copy.moveGaps(by: copy.repeatRule == task.repeatRule ? PlanDay.distance(from: day, to: draft.day) : 0)
            }
        }
        save(context)
        return copy
    }

    /// Hangs something from the basket, or moves a thing, to a day and a time.
    static func hang(_ task: PlannerTask, on day: Date, at minute: Int, context: ModelContext) -> Undo {
        let undo = Undo(before: [TaskSnapshot(task)])
        task.setDay(day)
        task.startMinute = minute
        if task.duration == 0 { task.duration = 15 }
        save(context)
        return undo
    }

    /// Takes one day's thing off the line and puts it in the basket.
    static func toBasket(_ task: PlannerTask, from day: Date, context: ModelContext) -> Undo {
        var undo = Undo(before: [TaskSnapshot(task)])
        if task.repeatRule == .once {
            task.setDay(nil)
        } else {
            let copy = task.copy(for: day)
            copy.setDay(nil)
            task.skip(day)
            context.insert(copy)
            undo.created = [copy.id]
        }
        save(context)
        return undo
    }

    /// Running late: moves each of `tasks` by `minutes` on this day only.
    static func shift(_ tasks: [PlannerTask], by minutes: Int, on day: Date, context: ModelContext) -> Undo {
        var undo = Undo(before: tasks.map(TaskSnapshot.init))
        for task in tasks {
            if task.repeatRule == .once {
                task.startMinute += minutes
            } else {
                let copy = task.copy(for: day)
                copy.startMinute += minutes
                task.skip(day)
                context.insert(copy)
                undo.created.append(copy.id)
            }
        }
        save(context)
        return undo
    }

    /// Empties the line, the basket and the shelf. The two ends of the day belong to the settings:
    /// they only go when the app starts over.
    static func deleteAll(andEnds: Bool = false, context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<PlannerTask>())) ?? []
        all.filter { andEnds || $0.anchor == nil }.forEach(context.delete)
        save(context)
    }

    static func save(_ context: ModelContext) {
        try? context.save()
        NotificationCenter.default.post(name: .tasksChanged, object: nil)
    }
}
