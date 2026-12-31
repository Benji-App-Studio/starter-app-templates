import Foundation

/// Every number and date the app prints, in one place so the screens agree.
enum Formats {
    /// "100" or "22.5" in the chosen unit, without the unit label.
    static func weightValue(_ kg: Double, _ units: WeightUnit) -> String {
        let value = units.display(kg)
        return value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never))
    }

    /// "100 kg" or "220 lb".
    static func weight(_ kg: Double, _ units: WeightUnit) -> String {
        "\(weightValue(kg, units)) \(units.rawValue)"
    }

    /// The distance between two weights, as the two shown numbers give it: 165.3 to 172 lb is "6.7 lb".
    static func weightGap(_ from: Double, _ to: Double, _ units: WeightUnit) -> String {
        let gap = abs(units.display(to) - units.display(from))
        return "\(gap.formatted(.number.precision(.fractionLength(0...1)).grouping(.never))) \(units.rawValue)"
    }

    /// Session volume in whole units with grouping: "12,480".
    static func volume(_ kg: Double, _ units: WeightUnit) -> String {
        Int(units.fromKilograms(kg).rounded()).formatted(.number)
    }

    /// "60 × 8", with a dash for a missing value.
    static func set(_ weightKg: Double?, _ reps: Int?, _ units: WeightUnit) -> String {
        let weight = weightKg.map { weightValue($0, units) } ?? "–"
        let count = reps.map(String.init) ?? "–"
        return "\(weight) × \(count)"
    }

    /// "48 min" or "1 h 12 min".
    static func duration(_ seconds: TimeInterval) -> String {
        let minutes = max(0, Int((seconds / 60).rounded()))
        guard minutes >= 60 else { return "\(minutes) min" }
        let hours = minutes / 60
        let rest = minutes % 60
        return rest == 0 ? "\(hours) h" : "\(hours) h \(rest) min"
    }

    /// "12:34" or "1:02:03" for the workout clock and the rest timer.
    static func clock(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let secs = total % 60
        let ss = secs < 10 ? "0\(secs)" : "\(secs)"
        guard hours > 0 else { return "\(minutes):\(ss)" }
        let mm = minutes < 10 ? "0\(minutes)" : "\(minutes)"
        return "\(hours):\(mm):\(ss)"
    }

    /// "Today", "Yesterday", "Tuesday", "12 Nov" or "12 Nov 2025".
    static func relativeDate(_ date: Date, now: Date = .now) -> String {
        let days = DateMath.daysAgo(date, now: now)
        switch days {
        case 0: return "Today"
        case 1: return "Yesterday"
        case 2..<7: return date.formatted(.dateTime.weekday(.wide))
        default:
            let sameYear = DateMath.calendar.component(.year, from: date) == DateMath.calendar.component(.year, from: now)
            return sameYear
                ? date.formatted(.dateTime.day().month(.abbreviated))
                : date.formatted(.dateTime.day().month(.abbreviated).year())
        }
    }

    /// "Not done yet", "Done today", "3 days ago", "2 weeks ago".
    static func ago(_ date: Date?, now: Date = .now) -> String {
        guard let date else { return "Not done yet" }
        let days = DateMath.daysAgo(date, now: now)
        if days <= 0 { return "Done today" }
        if days == 1 { return "Done yesterday" }
        if days < 14 { return "\(days) days ago" }
        return "\(Int((Double(days) / 7).rounded())) weeks ago"
    }

    /// "This week", or "Week of 24 Nov" for History's week sections.
    static func weekTitle(_ start: Date, isCurrent: Bool) -> String {
        isCurrent ? "This week" : "Week of \(shortDate(start))"
    }

    /// "12 Nov" for chart labels.
    static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated))
    }

    /// "18:05" or "6:05 PM", per the device setting.
    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    /// "1 set", "3 sets": English plurals for counts in meta lines.
    static func count(_ value: Int, _ singular: String, _ plural: String? = nil) -> String {
        "\(value) \(value == 1 ? singular : plural ?? singular + "s")"
    }
}
