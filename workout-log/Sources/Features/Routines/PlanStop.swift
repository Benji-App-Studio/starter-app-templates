import Foundation

/// One stop on My Plan: "Workout N", the routine it runs and whether it is done, next or ahead.
struct PlanStop: Identifiable {
    let number: Int
    let routine: Routine
    let state: PlanNodeState

    var id: Int { number }

    /// This week's stops: as many as the weekly goal, cycling through the plan's routines in order.
    /// The first `done` are ticked, the one after is next.
    static func week(routines: [Routine], goal: Int, done: Int) -> [PlanStop] {
        guard !routines.isEmpty else { return [] }
        return (0..<max(1, goal)).map { offset in
            let state: PlanNodeState = offset < done ? .done : offset == done ? .next : .upcoming
            return PlanStop(number: offset + 1, routine: routines[offset % routines.count], state: state)
        }
    }
}
