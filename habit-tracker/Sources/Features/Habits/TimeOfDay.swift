import Foundation

/// When in the day a habit belongs, for the filter on Today and the editor's time range.
nonisolated enum TimeOfDay: String, CaseIterable, Identifiable, Sendable {
    case anytime, morning, afternoon, evening

    var id: String { rawValue }

    var title: String {
        switch self {
        case .anytime: "Anytime"
        case .morning: "Morning"
        case .afternoon: "Afternoon"
        case .evening: "Evening"
        }
    }

    /// A time in this part of the day, for a first reminder.
    var clock: ClockTime {
        switch self {
        case .anytime: .usual
        case .morning: ClockTime(hour: 8, minute: 0)
        case .afternoon: ClockTime(hour: 14, minute: 0)
        case .evening: ClockTime(hour: 20, minute: 0)
        }
    }
}
