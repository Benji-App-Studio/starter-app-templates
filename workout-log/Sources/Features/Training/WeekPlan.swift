import Foundation
import SwiftData

/// The week as a plan: the sessions done so far and the ones still to do up to the goal (each with
/// the routine the rotation puts there), and the week board's numbers against last week. Counts
/// finished workouts only, so an open session never shows as done. Sessions still to do follow the
/// days trained, as the week ring does, so two sessions on one day never leave the ring and the table
/// disagreeing about what is left.
struct WeekPlan {
    let slots: [WeekSlot]
    let goal: Int
    let doneCount: Int
    /// The week ring's count: days with a finished session.
    let daysTrained: Int
    /// A session still to do has no routine to put in it (there are none).
    let lacksRoutine: Bool
    let setsDone: Int
    /// Checked sets so far plus the target sets of the routines still to do.
    let setsPlanned: Int
    let volumeKg: Double
    let lastWeekVolumeKg: Double
    let duration: TimeInterval
    let lastWeekDuration: TimeInterval
    /// Routines that already have a pending slot, so Home does not list them twice.
    let plannedRoutineIDs: Set<PersistentIdentifier>

    init(workouts: [Workout], routines: [Routine], goal: Int, now: Date = .now) {
        let start = DateMath.startOfWeek(now)
        let lastStart = DateMath.adding(days: -7, to: start)
        let finished = workouts.filter { $0.finishedAt != nil }
        let thisWeek = finished.filter { $0.startedAt >= start }.sorted { $0.startedAt < $1.startedAt }
        let lastWeek = finished.filter { $0.startedAt >= lastStart && $0.startedAt < start }

        let days = Set(thisWeek.map { DateMath.weekdayIndex($0.startedAt) }).count
        let pending = Self.rotation(routines, count: max(0, goal - days))
        var slots = thisWeek.enumerated().map { offset, workout in
            WeekSlot(number: offset + 1, kind: .done(workout), isBonus: offset >= goal && pending.isEmpty)
        }
        for (offset, routine) in pending.enumerated() {
            slots.append(WeekSlot(number: thisWeek.count + offset + 1, kind: .pending(routine), isNext: offset == 0))
        }

        self.slots = slots
        self.goal = goal
        doneCount = thisWeek.count
        daysTrained = days
        lacksRoutine = pending.contains { $0 == nil }
        setsDone = thisWeek.reduce(0) { $0 + $1.completedSets.count }
        setsPlanned = setsDone + pending.reduce(0) { $0 + ($1?.setCount ?? 0) }
        volumeKg = thisWeek.reduce(0) { $0 + $1.volumeKg }
        lastWeekVolumeKg = lastWeek.reduce(0) { $0 + $1.volumeKg }
        duration = thisWeek.reduce(0) { $0 + $1.duration }
        lastWeekDuration = lastWeek.reduce(0) { $0 + $1.duration }
        plannedRoutineIDs = Set(pending.compactMap { $0?.persistentModelID })
    }

    /// The routines for the next `count` sessions: the one that has waited longest, then the next
    /// longest, wrapping round. Nils when there are no routines.
    static func rotation(_ routines: [Routine], count: Int) -> [Routine?] {
        guard count > 0 else { return [] }
        guard !routines.isEmpty else { return Array(repeating: nil, count: count) }
        let waiting = routines.sorted(by: UpNext.waitedLonger)
        return (0..<count).map { waiting[$0 % waiting.count] }
    }
}
