/// Every exercise and routine in the app. Bundled, so the library works offline.
enum Catalog {
    static let exercises: [Exercise] = [
        Exercise(id: "calm-down", name: "Calm Down", category: .calm,
                 phases: [.inhale(4), .exhale(6)],
                 summary: "A longer breath out than in. The easiest one to start with."),
        Exercise(id: "slow-tide", name: "Slow Tide", category: .calm,
                 phases: [.inhale(6), .exhale(8)],
                 summary: "Long and slow, for when you have a few quiet minutes."),
        Exercise(id: "four-seven-eight", name: "4-7-8", category: .sleep,
                 phases: [.inhale(4), .hold(7), .exhale(8)],
                 summary: "A long hold and a very slow breath out. Many people use it in bed.",
                 how: "In through the nose, out through the mouth with a soft sound."),
        Exercise(id: "moon-breath", name: "Moon Breath", category: .sleep,
                 phases: [.inhale(4), .hold(2), .exhale(8)],
                 summary: "A short stop when you are full, then a long way out. For the end of the day."),
        Exercise(id: "rise-and-shine", name: "Rise and Shine", category: .energize,
                 phases: [.inhale(4), .hold(2), .exhale(3)],
                 summary: "A full breath in, a short stop, and out a little faster.",
                 how: "In and out through the nose."),
        Exercise(id: "quick-spark", name: "Quick Spark", category: .energize,
                 phases: [.inhale(1.5), .exhale(1.5)],
                 summary: "Short, quick breaths. Stop and breathe as usual if you feel light-headed.",
                 how: "In and out through the nose, from the belly."),
        Exercise(id: "box-breath", name: "Box Breath", category: .focus,
                 phases: [.inhale(4), .hold(4), .exhale(4), .rest(4)],
                 summary: "Four equal parts: in, hold, out, rest. Easy to remember.",
                 how: "In and out through the nose."),
        Exercise(id: "triangle", name: "Triangle", category: .focus,
                 phases: [.inhale(4), .hold(4), .exhale(4)],
                 summary: "Three equal parts. Box Breath without the rest at the end.",
                 how: "In and out through the nose."),
        Exercise(id: "double-sigh", name: "Double Sigh", category: .relief,
                 phases: [.inhale(2.5, reach: 0.8), .inhale(1, label: "Top up"), .exhale(6)],
                 summary: "Breathe in, take a little more on top, then one long sigh out."),
        Exercise(id: "let-go", name: "Let Go", category: .relief,
                 phases: [.inhale(4), .hold(4), .exhale(8)],
                 summary: "Hold for a moment, then let it all out slowly. For after a hard call."),
        Exercise(id: "even-flow", name: "Even Flow", category: .balance,
                 phases: [.inhale(5), .exhale(5)],
                 summary: "In and out take the same time: six breaths in a minute. Good at any hour.",
                 how: "In and out through the nose."),
        Exercise(id: "level-out", name: "Level Out", category: .balance,
                 phases: [.inhale(4), .hold(2), .exhale(4), .rest(2)],
                 summary: "Small stops when you are full and when you are empty."),
    ]

    static let routines: [Routine] = [
        Routine(id: "morning-rise", name: "Morning Rise", category: .energize,
                blurb: "A lively start, then four equal parts.",
                parts: [.init(exerciseID: "rise-and-shine", minutes: 2), .init(exerciseID: "box-breath", minutes: 2)]),
        Routine(id: "midday-reset", name: "Midday Reset", category: .balance,
                blurb: "A few sighs, then slow and even.",
                parts: [.init(exerciseID: "double-sigh", minutes: 1), .init(exerciseID: "even-flow", minutes: 3)]),
        Routine(id: "big-moment", name: "Before a Big Moment", category: .focus,
                blurb: "A few sighs, then Box Breath, before you have to speak or perform.",
                parts: [.init(exerciseID: "double-sigh", minutes: 1), .init(exerciseID: "box-breath", minutes: 3)]),
        Routine(id: "wind-down", name: "Wind Down", category: .sleep,
                blurb: "Three steps, each slower than the one before.",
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

    /// The kind of breath behind a saved session. Sessions keep the id, not the kind.
    static func category(of sourceID: String) -> Category {
        exercise(sourceID)?.category ?? routine(sourceID)?.category ?? .calm
    }
}
