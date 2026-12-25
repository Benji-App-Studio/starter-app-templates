import Foundation

/// One stop on My Plan: "Workout N", the routine it runs and whether it is done, next or ahead.
struct PlanStop: Identifiable {
    let number: Int
    let routine: Routine
    let state: PlanNodeState
    /// A done stop carries the workout that was logged for it. It can be another routine than the
    /// one planned for this stop, or an empty workout, so the card shows what was done.
    let logged: Workout?

    var id: Int { number }

    /// The name on the card: what was logged for a done stop, the planned routine otherwise.
    var title: String { logged?.name ?? routine.name }

    /// This week's stops: as many as the weekly goal. Each workout finished this week (`logged`,
    /// oldest first) ticks one stop. The stops after them cycle through the plan's routines, the
    /// one that has waited longest first, so the next stop is the routine Home puts up next.
    static func week(routines: [Routine], goal: Int, logged: [Workout]) -> [PlanStop] {
        guard !routines.isEmpty else { return [] }
        let done = logged.count
        let queue = routines.sorted(by: UpNext.waitedLonger)
        return (0..<max(1, goal)).map { offset in
            if offset < done {
                return PlanStop(number: offset + 1, routine: routines[offset % routines.count], state: .done, logged: logged[offset])
            }
            return PlanStop(number: offset + 1, routine: queue[(offset - done) % queue.count],
                            state: offset == done ? .next : .upcoming, logged: nil)
        }
    }
}
