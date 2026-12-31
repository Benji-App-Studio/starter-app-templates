import Foundation

/// Turns the onboarding answers into the starter routines. Experience, days and equipment pick the
/// split; equipment picks each exercise; minutes decide how many exercises and sets; the muscles trained
/// last decide which day comes first.
enum PlanBuilder {
    private static let setRange = 2...5

    static func plan(for profile: Profile, rest: Int = TrainingOptions.defaultRestSeconds) -> StarterPlan {
        let gear = gear(of: profile)
        let split = split(for: profile, gear: gear)
        let routines = split.days.map { routine($0, gear: gear, minutes: profile.durationMinutes, rest: rest) }
        return StarterPlan(splitName: split.name, routines: startingFresh(routines, trainedLast: profile.lastMuscles))
    }

    private static func gear(of profile: Profile) -> Set<Gear> {
        let ticked = Set(profile.equipment.compactMap(Gear.init))
        return profile.trainsInGym ? ticked.union([.machine, .gym]) : ticked
    }

    /// New lifters, one or two days a week and training without weights all do best on full body days.
    private static func split(for profile: Profile, gear: Set<Gear>) -> PlanSplit {
        let isNew = profile.experience != "intermediate" && profile.experience != "advanced"
        if isNew || profile.daysPerWeek < 3 || !gear.contains(where: \.isLoad) {
            return StarterPlans.fullBody
        }
        return profile.daysPerWeek == 4 ? StarterPlans.upperLower : StarterPlans.pushPullLegs
    }

    private static func routine(_ day: PlanSplit.Day, gear: Set<Gear>, minutes: Int, rest: Int) -> StarterRoutine {
        var ids: [String] = []
        for slot in day.slots where ids.count < exerciseCount(minutes: minutes) {
            let pick = slot.choices.first { id in
                !ids.contains(id) && ExerciseLibrary.byID[id]?.needs.isSubset(of: gear) == true
            }
            if let pick { ids.append(pick) }
        }
        let total = SessionLength.sets(minutes: minutes, exercises: ids.count, rest: rest)
        let entries = ids.enumerated().map { position, id in
            // The first exercises get the sets that don't divide evenly.
            let sets = total / ids.count + (position < total % ids.count ? 1 : 0)
            return StarterEntry(exerciseID: id, targetSets: min(max(sets, setRange.lowerBound), setRange.upperBound))
        }
        return StarterRoutine(name: day.name, entries: entries)
    }

    private static func exerciseCount(minutes: Int) -> Int {
        switch minutes {
        case ..<25: 3
        case ..<40: 4
        case ..<55: 5
        case ..<75: 6
        default: 8
        }
    }

    /// Keeps the order of the days but starts at the one that asks least of the muscles trained last.
    private static func startingFresh(_ routines: [StarterRoutine], trainedLast: [MuscleGroup]) -> [StarterRoutine] {
        func overlap(_ routine: StarterRoutine) -> Int {
            routine.entries.count { entry in
                ExerciseLibrary.byID[entry.exerciseID].map { trainedLast.contains($0.muscle) } ?? false
            }
        }
        guard let start = routines.indices.min(by: { overlap(routines[$0]) < overlap(routines[$1]) }) else { return routines }
        return Array(routines[start...] + routines[..<start])
    }
}
