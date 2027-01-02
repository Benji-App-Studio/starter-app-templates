import Foundation

/// All things sorted by day once, for the week and the month: asking every thing about every day gets
/// slow after a year of plans.
struct DayIndex {
    private var single: [String: [PlannerTask]] = [:]
    private var others: [PlannerTask] = []

    init(_ tasks: [PlannerTask]) {
        for task in tasks where !task.isInBasket {
            if task.repeatRule == .once { single[task.dayKey, default: []].append(task) } else { others.append(task) }
        }
    }

    func things(on day: Date) -> [PlannerTask] {
        LinePlan.things(others + (single[PlanDay.key(day)] ?? []), on: day)
    }
}
