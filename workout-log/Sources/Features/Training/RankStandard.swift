import Foundation

/// What a "Diamond" (ratio 1.0) lift looks like for one exercise: a multiple of body weight for its
/// estimated one-rep max, or a rep count for body-weight moves logged without load.
enum RankStandard: Sendable {
    case load(bodyweightMultiple: Double)
    case reps(Int)

    static func of(_ exerciseID: String, muscle: MuscleGroup) -> RankStandard {
        if let known = known[exerciseID] { return known }
        switch muscle {
        case .chest: return .load(bodyweightMultiple: 0.8)
        case .back: return .load(bodyweightMultiple: 0.8)
        case .shoulders: return .load(bodyweightMultiple: 0.45)
        case .arms: return .load(bodyweightMultiple: 0.4)
        case .legs: return .load(bodyweightMultiple: 1.0)
        case .core: return .reps(25)
        }
    }

    private static let known: [String: RankStandard] = [
        "bench-press": .load(bodyweightMultiple: 1.25),
        "incline-bench-press": .load(bodyweightMultiple: 1.05),
        "squat": .load(bodyweightMultiple: 1.6),
        "front-squat": .load(bodyweightMultiple: 1.25),
        "deadlift": .load(bodyweightMultiple: 2.0),
        "romanian-deadlift": .load(bodyweightMultiple: 1.4),
        "leg-press": .load(bodyweightMultiple: 2.6),
        "hip-thrust": .load(bodyweightMultiple: 1.8),
        "overhead-press": .load(bodyweightMultiple: 0.8),
        "barbell-row": .load(bodyweightMultiple: 1.1),
        "push-up": .reps(40),
        "pull-up": .reps(15),
        "dip": .reps(20),
        "plank": .reps(90),
        "bodyweight-squat": .reps(60),
        "glute-bridge": .reps(50),
        "lunge": .load(bodyweightMultiple: 0.8),
        "goblet-squat": .load(bodyweightMultiple: 0.6),
        "kettlebell-goblet-squat": .load(bodyweightMultiple: 0.6),
        "kettlebell-swing": .load(bodyweightMultiple: 0.6),
        "superman": .reps(40),
        "reverse-snow-angel": .reps(30),
        "pike-push-up": .reps(25),
        "diamond-push-up": .reps(30),
        "bench-dip": .reps(35),
    ]
}
