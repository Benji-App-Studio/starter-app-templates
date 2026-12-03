import Foundation

/// When in the day a habit belongs, for the Home time filter and the editor's time range.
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

    /// The part of the day `date` falls in. Anytime habits show in every part.
    static func current(_ date: Date = .now) -> TimeOfDay {
        switch DayMath.calendar.component(.hour, from: date) {
        case 5..<12: .morning
        case 12..<18: .afternoon
        default: .evening
        }
    }
}
