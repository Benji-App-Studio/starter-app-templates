import Foundation

/// How much of the goal belongs to this hour, if the day's water is spread from waking up to an hour before bed.
struct Pace {
    let wake: Int
    let sleep: Int

    /// 0 before waking, 1 from an hour before bed.
    func share(at date: Date, calendar: Calendar = .current) -> Double {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        var minute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        var end = sleep - 60
        if end <= wake { end += 24 * 60 }
        if minute < wake, minute + 24 * 60 <= end + 60 { minute += 24 * 60 }
        guard minute > wake else { return 0 }
        return min(1, Double(minute - wake) / Double(max(end - wake, 60)))
    }
}
