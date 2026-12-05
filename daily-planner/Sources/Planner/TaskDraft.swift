import Foundation

/// The task sheet's working copy. Nothing is saved until Create / Update / Duplicate.
struct TaskDraft: Equatable {
    var title = ""
    var symbol = "checkmark"
    /// Set once the person picks an icon, so typing no longer guesses one.
    var symbolPicked = false
    var color: TaskColor = .indigo
    var day: Date = PlanDay.today
    var inInbox = false
    var startMinute = PlanDay.nextQuarter
    var duration = 15
    var repeatRule: RepeatRule = .once
    var alerts: [TaskAlert] = [.atStart]
    var subtasks: [Subtask] = []
    var notes = ""

    init() {}

    init(day: Date?, start: Int?, color: TaskColor, alerts: [TaskAlert]) {
        self.day = day ?? PlanDay.today
        inInbox = day == nil
        startMinute = start ?? PlanDay.nextQuarter
        self.color = color
        self.alerts = alerts
    }

    init(task: PlannerTask) {
        title = task.title
        symbol = task.symbol
        symbolPicked = true
        color = task.color
        day = task.day ?? PlanDay.today
        inInbox = task.isInbox
        startMinute = task.startMinute
        duration = task.duration
        repeatRule = task.repeatRule
        alerts = task.alerts
        subtasks = task.subtasks
        notes = task.notes
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    var canSave: Bool { !trimmedTitle.isEmpty }

    /// Uses Pro features the free plan does not include.
    func needsPro(defaultAlerts: [TaskAlert]) -> Bool {
        if !inInbox && repeatRule != .once { return true }
        if !TaskSymbols.isFree(symbol) { return true }
        let allowed = Set(TaskAlert.defaults + defaultAlerts)
        return alerts.contains { !allowed.contains($0) }
    }

    /// Writes the draft into `task`.
    func apply(to task: PlannerTask) {
        task.title = trimmedTitle
        task.symbol = symbol
        task.color = color
        task.day = inInbox ? nil : PlanDay.start(day)
        task.startMinute = startMinute
        task.duration = duration
        task.repeatRule = inInbox ? .once : repeatRule
        task.alerts = alerts
        task.subtasks = subtasks.filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty }
        task.notes = notes
    }

    func makeTask() -> PlannerTask {
        let task = PlannerTask(title: trimmedTitle, symbol: symbol, color: color, day: nil,
                               startMinute: startMinute, duration: duration)
        apply(to: task)
        return task
    }
}
