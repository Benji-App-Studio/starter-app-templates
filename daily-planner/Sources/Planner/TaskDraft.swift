import Foundation

/// The editor's working copy. Nothing is saved until the button is pressed.
struct TaskDraft: Equatable {
    var title = ""
    var symbol = "checkmark"
    /// Set once the person picks a sign, so typing no longer guesses one.
    var symbolPicked = false
    var color: TaskColor = .indigo
    var day: Date
    /// The day it was opened on. Moving a repeat from Tuesday to Thursday moves all of it by two days.
    private let openedOn: Date
    /// A monthly repeat that is meant for the 31st keeps that, also when it is opened on February 28.
    private var monthDay: Int?
    var inBasket = false
    var startMinute = 9 * 60
    var duration = 30
    var repeatRule: RepeatRule = .once
    var alerts: [TaskAlert] = [.atStart]
    var subtasks: [Subtask] = []
    var notes = ""

    init(day: Date, start: Int, color: TaskColor, alerts: [TaskAlert]) {
        self.day = day
        openedOn = day
        startMinute = start
        self.color = color
        self.alerts = alerts
    }

    init(task: PlannerTask, day: Date) {
        title = task.title
        symbol = task.symbol
        symbolPicked = true
        color = task.color
        openedOn = task.repeatRule == .once ? task.day ?? day : day
        self.day = openedOn
        inBasket = task.isInBasket
        startMinute = task.startMinute
        duration = task.duration
        repeatRule = task.repeatRule
        if task.repeatRule == .monthly, let first = task.day {
            monthDay = task.monthDay ?? PlanDay.calendar.component(.day, from: first)
        }
        alerts = task.alerts
        subtasks = task.subtasks
        notes = task.notes
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    var canSave: Bool { !trimmedTitle.isEmpty }

    /// The day of the month a monthly repeat hangs on.
    var dayOfMonth: Int {
        let chosen = PlanDay.calendar.component(.day, from: day)
        return day == openedOn ? monthDay ?? chosen : chosen
    }

    /// Whether the steps are ticked. A repeat keeps its ticks by day, a single thing on the steps.
    mutating func tick(like steps: [Subtask]) {
        let done = Set(steps.filter(\.isDone).map(\.id))
        subtasks = subtasks.map { Subtask(id: $0.id, title: $0.title, isDone: done.contains($0.id)) }
    }

    /// Writes the draft into `task`. The day of a repeat is where the repeat starts.
    func apply(to task: PlannerTask) {
        task.title = trimmedTitle
        task.symbol = symbol
        task.color = color
        let rule: RepeatRule = inBasket ? .once : repeatRule
        let old = task.repeatRule
        let keepsStart = old != .once && rule == old
        let moved = PlanDay.distance(from: openedOn, to: day)
        if inBasket {
            task.setDay(nil)
        } else if keepsStart, let first = task.day {
            task.setDay(PlanDay.adding(moved, to: first))
        } else {
            task.setDay(day)
        }
        task.repeatRule = rule
        task.monthDay = rule == .monthly ? dayOfMonth : nil
        if rule == .once {
            task.skippedKeys = []
            task.lastKey = nil
        } else {
            task.moveGaps(by: keepsStart ? moved : 0)
        }
        task.startMinute = startMinute
        task.duration = duration
        task.alerts = alerts
        task.subtasks = subtasks.filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty }
        if old == .once, rule != .once {
            let done = task.subtasks.filter(\.isDone).map(\.id)
            if !done.isEmpty { task.ticks[task.dayKey] = done }
        }
        task.notes = notes
    }

    func makeTask() -> PlannerTask {
        let task = PlannerTask(title: trimmedTitle, symbol: symbol, color: color, day: nil,
                               startMinute: startMinute, duration: duration)
        apply(to: task)
        return task
    }
}
