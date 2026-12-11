/// Every exercise and routine in the app. Bundled, so the library works offline.
enum Catalog {
    static let exercises: [Exercise] = [
        Exercise(id: "calm-down", name: "Calm Down", category: .calm,
                 phases: [.inhale(4), .exhale(6)],
                 summary: "A longer breath out than in. The simplest way to slow down when things feel loud."),
        Exercise(id: "slow-tide", name: "Slow Tide", category: .calm,
                 phases: [.inhale(6), .exhale(8)],
                 summary: "Long, even waves of breath for when you have a few quiet minutes."),
        Exercise(id: "four-seven-eight", name: "4-7-8", category: .sleep,
                 phases: [.inhale(4), .hold(7), .exhale(8)],
                 summary: "A classic for falling asleep. The long hold and slow exhale help the body let go of the day.",
                 how: "In through the nose, a slow whoosh out through the mouth."),
        Exercise(id: "moon-breath", name: "Moon Breath", category: .sleep,
                 phases: [.inhale(4), .hold(2), .exhale(8)],
                 summary: "A gentle wind-down for bed with a soft pause at the top."),
        Exercise(id: "rise-and-shine", name: "Rise and Shine", category: .energize,
                 phases: [.inhale(4), .hold(2), .exhale(3)],
                 summary: "A full breath in and a brisk breath out to wake the body up.",
                 how: "In and out through the nose."),
        Exercise(id: "quick-spark", name: "Quick Spark", category: .energize,
                 phases: [.inhale(1.5), .exhale(1.5)],
                 summary: "Short, lively breaths for a quick lift. Stop and breathe normally if you feel light-headed.",
                 how: "In and out through the nose, from the belly."),
        Exercise(id: "box-breath", name: "Box Breath", category: .focus,
                 phases: [.inhale(4), .hold(4), .exhale(4), .rest(4)],
                 summary: "Four equal sides. Steady and easy to remember before a big moment.",
                 how: "In and out through the nose."),
        Exercise(id: "triangle", name: "Triangle", category: .focus,
                 phases: [.inhale(4), .hold(4), .exhale(4)],
                 summary: "Three even sides to settle a busy mind and get back to the task.",
                 how: "In and out through the nose."),
        Exercise(id: "double-sigh", name: "Double Sigh", category: .relief,
                 phases: [.inhale(2.5, reach: 0.8), .inhale(1, label: "Top up"), .exhale(6)],
                 summary: "Two sips in, one long sigh out. The fastest way to take the edge off."),
        Exercise(id: "let-go", name: "Let Go", category: .relief,
                 phases: [.inhale(4), .hold(4), .exhale(8)],
                 summary: "Hold, then empty out slowly. Good after a tense call or a hard moment."),
        Exercise(id: "even-flow", name: "Even Flow", category: .balance,
                 phases: [.inhale(5), .exhale(5)],
                 summary: "About six breaths a minute, in and out the same length. A steady rhythm for any time of day.",
                 how: "In and out through the nose."),
        Exercise(id: "level-out", name: "Level Out", category: .balance,
                 phases: [.inhale(4), .hold(2), .exhale(4), .rest(2)],
                 summary: "Small pauses at the top and bottom to even out your breathing."),
    ]

    static let routines: [Routine] = [
        Routine(id: "morning-rise", name: "Morning Rise", category: .energize,
                blurb: "Wake up the body, then steady the mind for the day.",
                parts: [.init(exerciseID: "rise-and-shine", minutes: 2), .init(exerciseID: "box-breath", minutes: 2)]),
        Routine(id: "midday-reset", name: "Midday Reset", category: .balance,
                blurb: "Clear the morning off and come back level.",
                parts: [.init(exerciseID: "double-sigh", minutes: 1), .init(exerciseID: "even-flow", minutes: 3)]),
        Routine(id: "big-moment", name: "Before a Big Moment", category: .focus,
                blurb: "Take the edge off, then find your focus.",
                parts: [.init(exerciseID: "double-sigh", minutes: 1), .init(exerciseID: "box-breath", minutes: 3)]),
        Routine(id: "wind-down", name: "Wind Down", category: .sleep,
                blurb: "Slow everything down and get ready for sleep.",
                parts: [.init(exerciseID: "calm-down", minutes: 2), .init(exerciseID: "four-seven-eight", minutes: 3),
                        .init(exerciseID: "moon-breath", minutes: 3)]),
    ]

    static func exercise(_ id: String) -> Exercise? {
        exercises.first { $0.id == id }
    }

    static func routine(_ id: String) -> Routine? {
        routines.first { $0.id == id }
    }

    /// Exercises for a set of goals, best first, without repeats.
    static func recommended(for goals: [Goal]) -> [Exercise] {
        let order = (goals.isEmpty ? [Goal.stress] : goals).flatMap(\.categories)
        var seen = Set<String>()
        return order.flatMap { category in exercises.filter { $0.category == category } }
            .filter { seen.insert($0.id).inserted }
    }

    static let durations = [1, 3, 5, 10]
}
