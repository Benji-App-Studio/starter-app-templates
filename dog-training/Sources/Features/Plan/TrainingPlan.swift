import Foundation

/// Builds the plan from the onboarding answers: the welcome course, the pledges and the essentials, then a
/// course for each chosen goal, then what matters most at the dog's age, each with a command after it, then
/// the rest with a game in between. Commands the dog already knew come last, done.
enum TrainingPlan {
    /// Plan steps per level.
    static let levelSize = 6

    static func nodes(for dog: DogProfile) -> [PlanNode] {
        var courses = Library.courses
        func take(where matches: (Course) -> Bool) -> Course? {
            courses.firstIndex(where: matches).map { courses.remove(at: $0) }
        }

        var nodes: [PlanNode] = []
        if let welcome = take(where: { $0.id == "welcome" }) { nodes.append(.course(welcome)) }
        nodes.append(.commitment)
        if let essentials = take(where: { $0.id == "essentials" }) { nodes.append(.course(essentials)) }

        let all = Library.commands.filter { $0.group == "basic" } + Library.commands.filter { $0.group != "basic" }
        var commands = all.filter { !dog.knownCommands.contains($0.id) }

        let goals = OnboardingConfig.issueOptions.map(\.id).filter(dog.issues.contains)
        let first = goals.compactMap { goal in take { $0.issue == goal } }
            + firstCourses(for: dog).compactMap { id in take { $0.id == id } }
        for course in first {
            nodes.append(.course(course))
            if !commands.isEmpty { nodes.append(.command(commands.removeFirst())) }
        }

        // The rest: three commands, a course, three commands, a game.
        var games = courses.filter { $0.kind == .game }
        courses.removeAll { $0.kind == .game }
        var takesGame = true
        while !commands.isEmpty || !courses.isEmpty || !games.isEmpty {
            nodes += commands.prefix(3).map(PlanNode.command)
            commands.removeFirst(min(3, commands.count))
            if takesGame, !games.isEmpty || courses.isEmpty {
                if !games.isEmpty { nodes.append(.course(games.removeFirst())) }
            } else if !courses.isEmpty {
                nodes.append(.course(courses.removeFirst()))
            }
            takesGame.toggle()
        }
        return nodes + all.filter { dog.knownCommands.contains($0.id) }.map(PlanNode.command)
    }

    /// Courses that come before the others: by age, and settling in for a dog from a shelter.
    private static func firstCourses(for dog: DogProfile) -> [String] {
        let byAge = switch dog.age {
        case "puppy", "young": ["potty", "nipping", "chewing", "social"]
        case "adolescent": ["leash", "recall", "jumping"]
        case "adult": ["leash", "recall", "settle"]
        default: ["settle", "alone", "recall"]
        }
        return dog.fromShelter ? ["settle", "alone"] + byAge : byAge
    }
}
