import Foundation

/// A circuit of moves done back to back with short rests. The catalog is bundled; nothing is fetched.
/// The ones a person makes are `OwnWorkout`s, which turn into this.
struct Workout: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let symbol: String
    let exercises: [Exercise]
    /// Free without a subscription. Everything else is part of Pro.
    let isFree: Bool

    /// The moves with swaps applied for the person's limitations.
    func moves(for limitations: Set<Limitation>) -> [Move] {
        Self.moves(of: exercises, for: limitations)
    }

    /// Several moves can have the same gentler one. A workout takes it once, and the others get
    /// another gentle move, so nothing is done twice while there is a move left that fits.
    static func moves(of exercises: [Exercise], for limitations: Set<Limitation>) -> [Move] {
        let adapted = exercises.map { $0.adapted(for: limitations) }
        var taken = Set(adapted.filter { $0.reason == nil }.map(\.exercise))
        var previous: Exercise?
        return zip(exercises, adapted).enumerated().map { index, pair in
            let (original, swap) = pair
            var exercise = swap.exercise
            if swap.reason != nil {
                if taken.contains(exercise) {
                    // With none left, a move comes back, but not right after itself.
                    exercise = exercise.alternative(for: limitations, avoiding: taken)
                        ?? exercise.alternative(for: limitations, avoiding: previous.map { [$0] } ?? [])
                        ?? exercise
                }
                taken.insert(exercise)
            }
            previous = exercise
            return Move(index: index, original: original, exercise: exercise, swapReason: swap.reason)
        }
    }

    static let classic = Workout(
        id: "classic", title: "Classic Seven", summary: "Whole body, the original circuit",
        symbol: "bolt.heart.fill",
        exercises: [.jumpingJacks, .wallSit, .pushUp, .crunch, .stepUp, .squat,
                    .tricepsDip, .plank, .highKnees, .lunge, .pushUpRotation, .sidePlank],
        isFree: true
    )

    static let core = Workout(
        id: "core", title: "Core Seven", summary: "Planks, bridges and slow control",
        symbol: "circle.grid.cross.fill",
        exercises: [.crunch, .plank, .deadBug, .sidePlank, .birdDog, .gluteBridge,
                    .superman, .standingCrunch, .forearmPlank, .pushUpRotation],
        isFree: false
    )

    static let lower = Workout(
        id: "lower", title: "Legs and Glutes", summary: "Squats, lunges and a long wall sit",
        symbol: "figure.step.training",
        exercises: [.jumpingJacks, .squat, .lunge, .wallSit, .gluteBridge, .stepUp,
                    .calfRaise, .sideLegRaise, .highKnees, .march],
        isFree: false
    )

    static let upper = Workout(
        id: "upper", title: "Arms and Chest", summary: "Push-ups, dips and strong shoulders",
        symbol: "figure.strengthtraining.functional",
        exercises: [.jumpingJacks, .pushUp, .tricepsDip, .plank, .pushUpRotation,
                    .superman, .forearmPlank, .sidePlank, .birdDog],
        isFree: false
    )

    static let quiet = Workout(
        id: "quiet", title: "Quiet Seven", summary: "No jumping, kind to neighbors downstairs",
        symbol: "moon.fill",
        exercises: [.march, .stepJacks, .squat, .gluteBridge, .plank, .lunge,
                    .calfRaise, .deadBug, .sideLegRaise, .standingCrunch, .birdDog, .wallSit],
        isFree: false
    )

    static let cardio = Workout(
        id: "cardio", title: "Cardio Blast", summary: "Fast moves to lift your heart rate",
        symbol: "flame.fill",
        exercises: [.jumpingJacks, .highKnees, .stepUp, .squat, .stepJacks,
                    .lunge, .march, .standingCrunch, .pushUpRotation, .calfRaise],
        isFree: false
    )

    static let all: [Workout] = [.classic, .cardio, .core, .lower, .upper, .quiet]

    /// The bundled workout or the own workout with this id.
    static func with(id: String, own: [OwnWorkout]) -> Workout? {
        all.first { $0.id == id } ?? own.lazy.map(\.workout).first { $0.id == id }
    }

    /// The ids of the workouts you made start with this.
    nonisolated static let ownPrefix = "own-"
}
