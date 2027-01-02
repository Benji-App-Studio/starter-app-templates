import Foundation

/// Reads a typed line like "Gym tomorrow 6pm 45 min" and takes the day, time and length out of it.
/// All of it happens on the phone with the system's own date reader.
struct QuickText: Equatable {
    var title: String
    var day: Date?
    var minute: Int?
    var duration: Int?

    var isPlain: Bool { day == nil && minute == nil && duration == nil }

    init(_ text: String, today: Date) {
        var rest = text
        duration = Self.takeDuration(from: &rest)
        // A month or a year in "pay 2026 taxes" is not a plan, so only near dates count.
        if let detector = Self.detector {
            let range = NSRange(rest.startIndex..., in: rest)
            for match in detector.matches(in: rest, range: range).reversed() {
                guard let found = match.date, let span = Range(match.range, in: rest) else { continue }
                let words = String(rest[span])
                let hasTime = Self.namesTime(words)
                let hasDay = Self.namesDay(words)
                guard hasTime || hasDay else { continue }
                let days = PlanDay.distance(from: today, to: found)
                guard days >= -1, days <= 366 else { continue }
                if hasTime { minute = PlanDay.minuteOfDay(found) }
                if hasDay { day = max(PlanDay.start(found), today) }
                if match.duration > 0, duration == nil, hasTime { duration = Int(match.duration / 60) }
                rest.removeSubrange(span)
            }
        }
        rest = rest.replacing(/\s{2,}/, with: " ")
            .replacing(/(?i)\s+(at|on|for|from|by|in)\s*$/, with: "")
            .replacing(/(?i)\s+(at|on|for|from)\s+(?=(at|on|for|from)\b)/, with: " ")
            .trimmingCharacters(in: CharacterSet(charactersIn: " ,;-"))
        title = rest.isEmpty ? text.trimmingCharacters(in: .whitespacesAndNewlines) : rest
        if rest.isEmpty { day = nil; minute = nil; duration = nil }
    }

    private static let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)

    /// "45 min", "1h", "1.5 hours", "1 h 30", "for 2 hours".
    private static func takeDuration(from text: inout String) -> Int? {
        let long = /(?i)(?:\bfor\s+)?\b(\d{1,2})\s*(?:h|hr|hrs|hour|hours)\s*(\d{1,2})\s*(?:m|min|mins|minutes)?\b(?![:.]\d|\s*[ap]\.?m\b)/
        // In "1h 18:30" the second number is a time, not minutes.
        if let match = text.firstMatch(of: long), let hours = Int(match.1), let minutes = Int(match.2), minutes < 60 {
            return take(hours * 60 + minutes, match.range, &text)
        }
        let hours = /(?i)(?:\bfor\s+)?\b(\d{1,2}(?:[.,]\d)?)\s*(?:h|hr|hrs|hour|hours)\b/
        if let match = text.firstMatch(of: hours), let value = Double(match.1.replacing(",", with: ".")) {
            return take(Int(value * 60), match.range, &text)
        }
        let minutes = /(?i)(?:\bfor\s+)?\b(\d{1,3})\s*(?:m|min|mins|minute|minutes)\b/
        if let match = text.firstMatch(of: minutes), let value = Int(match.1) {
            return take(value, match.range, &text)
        }
        return nil
    }

    private static func take(_ value: Int, _ range: Range<String.Index>, _ text: inout String) -> Int? {
        guard (1...720).contains(value) else { return nil }
        text.replaceSubrange(range, with: " ")
        return value
    }

    private static func namesTime(_ words: String) -> Bool {
        words.contains(/(?i)\d{1,2}[:.]\d{2}|\d\s*(am|pm|a\.m|p\.m)\b|\b(noon|midnight|tonight|morning|afternoon|evening)\b/)
    }

    private static func namesDay(_ words: String) -> Bool {
        words.contains(/(?i)\b(today|tonight|tomorrow|mon|tue|wed|thu|fri|sat|sun|next|jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)|\d{1,2}[\/.-]\d{1,2}([\/.-]|$|\s)/)
    }
}
