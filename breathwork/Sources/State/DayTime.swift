import Foundation

/// When someone wants to be reminded. Picked in the first run; sets the first reminder.
enum DayTime: String, CaseIterable, Identifiable {
    case morning, afternoon, evening

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morning: "Morning"
        case .afternoon: "Afternoon"
        case .evening: "Evening"
        }
    }

    /// Hour and minute of the first reminder.
    var reminderTime: (hour: Int, minute: Int) {
        switch self {
        case .morning: (8, 0)
        case .afternoon: (13, 0)
        case .evening: (21, 30)
        }
    }

    /// "8:00 AM" or "08:00", as the iPhone shows times.
    var clock: String {
        let time = reminderTime
        return (Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: .now) ?? .now)
            .formatted(date: .omitted, time: .shortened)
    }
}
