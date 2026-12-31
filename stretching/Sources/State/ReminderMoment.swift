import Foundation

/// The parts of the day you can choose for a reminder.
enum ReminderMoment: CaseIterable {
    case morning, midday, evening

    init(at time: Date) {
        switch Calendar.current.component(.hour, from: time) {
        case 4..<11: self = .morning
        case 11..<16: self = .midday
        default: self = .evening
        }
    }

    var title: String {
        switch self {
        case .morning: "In the morning"
        case .midday: "At midday"
        case .evening: "In the evening"
        }
    }

    /// Minutes after midnight.
    var minutes: Int {
        switch self {
        case .morning: 7 * 60 + 30
        case .midday: 12 * 60 + 30
        case .evening: 19 * 60
        }
    }
}
