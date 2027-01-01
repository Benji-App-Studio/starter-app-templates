import Foundation

/// How often a transaction comes back. Occurrences are written into the ledger as their dates arrive.
nonisolated enum RepeatRule: String, CaseIterable, Identifiable, Codable, Sendable {
    case never, daily, weekly, fortnightly, monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .never: "Never"
        case .daily: "Daily"
        case .weekly: "Weekly"
        case .fortnightly: "Every 2 weeks"
        case .monthly: "Monthly"
        }
    }

    /// The first occurrence after `date` in a series that began at `first`. It counts from the first
    /// row, so a bill of the 31st comes on the last day of a short month and on the 31st again after it.
    func next(after date: Date, first: Date, calendar: Calendar = .current) -> Date? {
        let component: Calendar.Component
        let length: Int
        switch self {
        case .never: return nil
        case .daily: (component, length) = (.day, 1)
        case .weekly: (component, length) = (.day, 7)
        case .fortnightly: (component, length) = (.day, 14)
        case .monthly: (component, length) = (.month, 1)
        }
        let gone = calendar.dateComponents([component], from: first, to: date).value(for: component) ?? 0
        var step = max(gone / length, 0)
        while let next = calendar.date(byAdding: component, value: step * length, to: first) {
            if next > date { return next }
            step += 1
        }
        return nil
    }
}
