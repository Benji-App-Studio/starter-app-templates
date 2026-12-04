import Foundation

/// The starter routines written after onboarding, picked by the `experience` answer.
/// New lifters get the two full-body days.
enum StarterPlans {
    static func plan(forExperience experience: String?) -> StarterPlan {
        switch experience {
        case "intermediate": pushPullLegs
        case "advanced": upperLower
        default: fullBody
        }
    }

    private static func sets(_ id: String, _ count: Int = 3) -> StarterEntry {
        StarterEntry(exerciseID: id, targetSets: count)
    }

    static let fullBody = StarterPlan(splitName: "Full body A / B", routines: [
        StarterRoutine(name: "Full Body A", entries: [
            sets("squat"), sets("bench-press"), sets("lat-pulldown"), sets("dumbbell-shoulder-press"), sets("plank"),
        ]),
        StarterRoutine(name: "Full Body B", entries: [
            sets("deadlift"), sets("incline-dumbbell-press"), sets("seated-cable-row"), sets("leg-press"), sets("hanging-knee-raise"),
        ]),
    ])

    static let pushPullLegs = StarterPlan(splitName: "Push / Pull / Legs", routines: [
        StarterRoutine(name: "Push", entries: [
            sets("bench-press", 4), sets("overhead-press"), sets("incline-dumbbell-press"), sets("lateral-raise"), sets("triceps-pushdown"),
        ]),
        StarterRoutine(name: "Pull", entries: [
            sets("deadlift"), sets("pull-up"), sets("barbell-row"), sets("face-pull"), sets("biceps-curl"),
        ]),
        StarterRoutine(name: "Legs", entries: [
            sets("squat", 4), sets("romanian-deadlift"), sets("leg-press"), sets("leg-curl"), sets("calf-raise", 4),
        ]),
    ])

    static let upperLower = StarterPlan(splitName: "Upper / Lower", routines: [
        StarterRoutine(name: "Upper A", entries: [
            sets("bench-press", 4), sets("barbell-row", 4), sets("overhead-press"), sets("lat-pulldown"), sets("biceps-curl"), sets("triceps-pushdown"),
        ]),
        StarterRoutine(name: "Lower A", entries: [
            sets("squat", 4), sets("romanian-deadlift"), sets("leg-press"), sets("leg-curl"), sets("calf-raise", 4),
        ]),
        StarterRoutine(name: "Upper B", entries: [
            sets("incline-bench-press", 4), sets("pull-up", 4), sets("dumbbell-shoulder-press"), sets("seated-cable-row"), sets("hammer-curl"), sets("skull-crusher"),
        ]),
        StarterRoutine(name: "Lower B", entries: [
            sets("deadlift", 4), sets("front-squat"), sets("bulgarian-split-squat"), sets("hip-thrust"), sets("hanging-knee-raise"),
        ]),
    ])
}
