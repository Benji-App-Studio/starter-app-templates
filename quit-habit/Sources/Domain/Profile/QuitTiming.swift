import Foundation

/// When the person wants to quit. Decides the quit-date step and the pre-quit state.
nonisolated enum QuitTiming: String, Codable, CaseIterable, Identifiable, Sendable {
    case now, soon, alreadyQuit, unsure

    var id: String { rawValue }

    var title: String {
        switch self {
        case .now: "Now"
        case .soon: "Soon"
        case .alreadyQuit: "I have already quit"
        case .unsure: "I don't know"
        }
    }

    /// "I don't know" skips the date step and leaves the quit date unset.
    var asksForDate: Bool { self != .unsure }

    /// Where the date picker starts.
    func defaultDate(now: Date, calendar: Calendar = .current) -> Date {
        switch self {
        case .now, .unsure:
            return now
        case .soon:
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
            return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) ?? tomorrow
        case .alreadyQuit:
            return calendar.date(byAdding: .day, value: -1, to: now) ?? now
        }
    }

    /// The dates the picker allows for this answer.
    func range(now: Date, calendar: Calendar = .current) -> ClosedRange<Date> {
        let past = calendar.date(byAdding: .year, value: -10, to: now) ?? now
        let future = calendar.date(byAdding: .year, value: 1, to: now) ?? now
        switch self {
        case .now, .alreadyQuit, .unsure: return past...now
        case .soon: return now...future
        }
    }
}
