import Foundation

/// The editable copy of one reminder while its sheet is open.
struct ReminderDraft {
    var type: ReminderType
    var isRecurring: Bool
    var title = ""
    var interval = 180
    var times: [Date] = []
    var date = Date.now.addingTimeInterval(3600)
    var nap: NapDraft

    init(route: ReminderRoute, dayStart: Int, dayEnd: Int) {
        switch route {
        case .new(let type, let recurring):
            self.type = type
            isRecurring = recurring
            nap = NapDraft(wake: dayStart, bed: dayEnd)
        case .edit(let reminder):
            type = reminder.type
            isRecurring = reminder.isRecurring
            title = reminder.title
            interval = reminder.intervalMinutes
            times = reminder.times.map(NapDraft.date)
            date = reminder.date ?? date
            nap = NapDraft(reminder: reminder)
        }
    }

    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var isValid: Bool {
        guard isRecurring else { return !trimmedTitle.isEmpty && date > .now }
        return switch type {
        case .feed, .pump: interval > 0
        case .custom: !trimmedTitle.isEmpty && !times.isEmpty
        case .nap: nap.wake < nap.bed
        }
    }

    func apply(to reminder: Reminder) {
        reminder.typeRaw = type.rawValue
        reminder.title = trimmedTitle
        reminder.intervalMinutes = interval
        reminder.date = isRecurring ? nil : date
        reminder.isOn = true
        if isRecurring && type == .nap {
            nap.apply(to: reminder)
        } else {
            reminder.times = times.map(NapDraft.minutes).sorted()
        }
    }
}
