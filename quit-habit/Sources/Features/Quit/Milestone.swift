import Foundation

/// A marker on the trail. Written about time and effort, never about health.
nonisolated struct Milestone: Identifiable, Hashable {
    let id: String
    let after: TimeInterval
    let title: String
    let body: String

    static let all: [Milestone] = [
        Milestone(id: "h12", after: 12 * DurationParts.hour, title: "12 hours", body: "Half a day. The first one is the hardest to start."),
        Milestone(id: "d1", after: DurationParts.day, title: "1 day", body: "A full day without it. You know it is possible now."),
        Milestone(id: "d3", after: 3 * DurationParts.day, title: "3 days", body: "Three mornings that began differently."),
        Milestone(id: "w1", after: 7 * DurationParts.day, title: "1 week", body: "Seven days. The old routine has had a week to loosen."),
        Milestone(id: "w2", after: 14 * DurationParts.day, title: "2 weeks", body: "Two weeks in. Notice how ordinary a free day has become."),
        Milestone(id: "m1", after: 30 * DurationParts.day, title: "1 month", body: "A month. Thirty days of choosing this, one at a time."),
        Milestone(id: "m2", after: 60 * DurationParts.day, title: "2 months", body: "Two months. This is a habit now, the good kind."),
        Milestone(id: "m3", after: 90 * DurationParts.day, title: "3 months", body: "A quarter of a year. Remember day one?"),
        Milestone(id: "m6", after: 180 * DurationParts.day, title: "6 months", body: "Half a year free. Look how far the money has come."),
        Milestone(id: "y1", after: 365 * DurationParts.day, title: "1 year", body: "One year. You did this one day at a time."),
    ]
}
