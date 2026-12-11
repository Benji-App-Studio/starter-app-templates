import Foundation

/// What goes into a doctor report.
struct ReportOptions {
    enum Range: String, CaseIterable, Identifiable {
        case days30, days90, all, custom
        var id: String { rawValue }
        var title: String {
            switch self {
            case .days30: "30 days"
            case .days90: "90 days"
            case .all: "All"
            case .custom: "Custom"
            }
        }
    }

    var range: Range = .days90
    var customStart = Calendar.current.date(byAdding: .month, value: -1, to: .now) ?? .now
    var customEnd = Date.now
    var includeNotes = true
    var name = ""

    /// The window as dates; `earliest` is the first record, used for "All".
    func window(earliest: Date?) -> (start: Date, end: Date) {
        let calendar = Calendar.current
        let now = Date.now
        switch range {
        case .days30: return (ReportPeriod.days30.start(now: now) ?? now, now)
        case .days90: return (ReportPeriod.days90.start(now: now) ?? now, now)
        case .all: return (calendar.startOfDay(for: earliest ?? now), now)
        case .custom:
            let start = calendar.startOfDay(for: min(customStart, customEnd))
            let endDay = calendar.startOfDay(for: max(customStart, customEnd))
            let end = calendar.date(byAdding: DateComponents(day: 1, second: -1), to: endDay) ?? endDay
            return (start, min(end, now))
        }
    }
}
