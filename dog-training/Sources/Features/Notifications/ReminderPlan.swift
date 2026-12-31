import Foundation

/// Everything the app wants to be notified about, taken from the settings and the calendar.
/// `MainView` builds it; each change replaces what iOS has waiting.
nonisolated struct ReminderPlan: Equatable, Sendable {
    let training: TrainingReminder
    let dogName: String
    let events: [EventNotice]
}

/// The notice before one calendar event.
nonisolated struct EventNotice: Equatable, Sendable {
    let id: String
    let title: String
    let date: Date
    let repeats: EventRepeat
    let minutesBefore: Int

    /// Nil when the event asks for no notice.
    @MainActor init?(_ event: CareEvent) {
        guard let minutes = event.notifyMinutes else { return nil }
        id = event.notificationID
        title = event.title
        date = event.date
        repeats = EventRepeat(rawValue: event.repeats) ?? .none
        minutesBefore = minutes
    }

    var body: String {
        let time = date.formatted(date: .omitted, time: .shortened)
        return switch minutesBefore {
        case 0: "Starting now."
        case 1440: "Tomorrow at \(time)."
        default: "Coming up at \(time)."
        }
    }

    /// When the notice for an event at `date` is due. A day before keeps the hour when the clocks change.
    static func due(_ minutes: Int, before date: Date) -> Date {
        let (unit, value): (Calendar.Component, Int) = minutes == 1440 ? (.day, -1) : (.minute, -minutes)
        return Calendar.current.date(byAdding: unit, value: value, to: date) ?? date
    }

    /// The next notices after `now`, soonest first.
    func next(_ count: Int, after now: Date) -> [Date] {
        guard let unit = repeats.unit else {
            return [Self.due(minutesBefore, before: date)].filter { $0 > now }
        }
        let calendar = Calendar.current
        let step = repeats == .weekly ? 7 : 1
        let passed = max(0, (calendar.dateComponents([unit], from: date, to: now).value(for: unit) ?? 0) / step)
        // One before and two after the span: a notice comes earlier than its event.
        return (max(0, passed - 1)...(passed + count + 2))
            .compactMap { calendar.date(byAdding: unit, value: $0 * step, to: date) }
            .map { Self.due(minutesBefore, before: $0) }
            .filter { $0 > now }
            .prefix(count)
            .map(\.self)
    }

    /// The parts of the date iOS can repeat by itself, nil when it would get some of them wrong: the
    /// 29th to the 31st, and a notice that falls in the month before its event.
    var repeatingParts: DateComponents? {
        let calendar = Calendar.current
        let due = Self.due(minutesBefore, before: date)
        let everyMonth = calendar.component(.day, from: date) <= 28 && calendar.isDate(date, equalTo: due, toGranularity: .month)
        return switch repeats {
        case .none: nil
        case .daily: calendar.dateComponents([.hour, .minute], from: due)
        case .weekly: calendar.dateComponents([.weekday, .hour, .minute], from: due)
        case .monthly: everyMonth ? calendar.dateComponents([.day, .hour, .minute], from: due) : nil
        case .yearly: everyMonth ? calendar.dateComponents([.month, .day, .hour, .minute], from: due) : nil
        }
    }
}

private nonisolated extension EventRepeat {
    var unit: Calendar.Component? {
        switch self {
        case .none: nil
        case .daily, .weekly: .day
        case .monthly: .month
        case .yearly: .year
        }
    }
}
