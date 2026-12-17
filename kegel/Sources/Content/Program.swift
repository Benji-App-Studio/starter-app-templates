import Foundation

/// The training program. Everything is generated on the device from the level, which rises with
/// the number of days that had at least one Kegel session.
enum Program {
    static let maxLevel = 6
    static let daysPerLevel = 5
    /// Kegel sessions a day; the third is optional.
    static let sessionsPerDay = 3

    static func level(forCompletedDays days: Int) -> Int {
        min(maxLevel, 1 + days / daysPerLevel)
    }

    /// Long-hold length: 3 seconds at level 1, 8 at level 6.
    static func holdSeconds(level: Int) -> Int {
        2 + level
    }

    static func kegelSession(level: Int, slot: Int, rest: Int = 10) -> Routine {
        let hold = holdSeconds(level: level)
        var builder = PhaseBuilder()
        builder.ready("Sit or lie down, relax your belly and thighs.")
        switch slot {
        case 1:
            builder.reps(name: "Quick flicks", count: 10, squeeze: 1, relax: 1,
                         cue: "Lift fast, let go fully.")
            builder.rest(seconds: rest)
            builder.reps(name: "Long holds", count: 6 + level / 2, squeeze: hold, relax: hold,
                         cue: "Lift and hold. Keep breathing.")
        case 2:
            builder.reps(name: "Long holds", count: 8, squeeze: hold, relax: hold,
                         cue: "Lift and hold. Keep breathing.")
            builder.rest(seconds: rest)
            builder.reps(name: "Quick flicks", count: 12, squeeze: 1, relax: 1,
                         cue: "Lift fast, let go fully.")
        default:
            builder.reps(name: "Endurance holds", count: 5, squeeze: hold + 3, relax: hold + 2,
                         cue: "Hold gently. Ease off if you shake.")
            builder.rest(seconds: rest)
            builder.reps(name: "Quick flicks", count: 15, squeeze: 1, relax: 1,
                         cue: "Lift fast, let go fully.")
        }
        let titles = ["Morning wake-up", "Steady holds", "Endurance"]
        return Routine(kind: .kegel, slot: slot, level: level, title: titles[max(0, min(slot, 3) - 1)],
                       phases: builder.phases)
    }

    static func coreRoutine(level: Int, rest: Int = 15) -> Routine {
        let work = min(50, 25 + level * 5)
        var builder = PhaseBuilder()
        builder.ready("Clear a little floor space.")
        let moves: [(String, String, String)] = [
            ("Glute bridge", "Feet flat, lift hips, squeeze at the top.", "figure.cooldown"),
            ("Bird dog", "Opposite arm and leg long, back flat.", "figure.core.training"),
            ("Bodyweight squat", "Sit back, chest up, knees over toes.", "figure.strengthtraining.functional"),
            ("Dead bug", "Low back pressed down, move slowly.", "figure.mind.and.body"),
            ("Side plank", "Hips high, switch sides halfway.", "figure.highintensity.intervaltraining"),
        ]
        for (index, move) in moves.enumerated() {
            builder.work(name: move.0, seconds: work, cue: move.1, symbol: move.2)
            if index < moves.count - 1 { builder.rest(seconds: rest) }
        }
        return Routine(kind: .fitness, slot: 0, level: level, title: "5 core exercises", phases: builder.phases)
    }

    static func breathing(level: Int) -> Routine {
        let exhale = min(8, 5 + level / 2)
        var builder = PhaseBuilder()
        builder.ready("Sit tall, one hand on your belly.")
        builder.breaths(name: "Belly breathing", count: 8, inhale: 4, exhale: exhale,
                        cue: "Belly rises on the way in, pelvic floor softens.")
        return Routine(kind: .breathing, slot: 0, level: level, title: "Diaphragmatic breathing",
                       phases: builder.phases)
    }
}
