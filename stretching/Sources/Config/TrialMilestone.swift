import Foundation

/// One knot on the line of free days.
struct TrialMilestone: Identifiable {
    /// 0 is today.
    let daysFromNow: Int
    let detail: String

    var id: Int { daysFromNow }

    var title: String {
        guard daysFromNow > 0, let date = Calendar.current.date(byAdding: .day, value: daysFromNow, to: .now) else { return "Today" }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }
}
