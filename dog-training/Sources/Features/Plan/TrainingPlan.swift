import Foundation

/// Builds the plan path from the onboarding answers: the welcome course and the pledges, the
/// essentials, then a course for each chosen goal with a command after it, then the remaining
/// commands, programs, other courses and games. Commands the dog knows still appear, already done.
enum TrainingPlan {
    /// Plan steps per level.
    static let levelSize = 6

    static func nodes(for dog: DogProfile) -> [PlanNode] {
        let courses = Library.courses
        var nodes: [PlanNode] = []
        var used: Set<String> = []

        func add(_ course: Course?) {
            guard let course, !used.contains(course.id) else { return }
            used.insert(course.id)
            nodes.append(.course(course))
        }

        add(Library.course("welcome"))
        nodes.append(.commitment)
        add(Library.course("essentials"))

        let chosen = OnboardingConfig.issueOptions.map(\.id).filter(dog.issues.contains)
        var commands = Library.commands.filter { $0.group == "basic" } + Library.commands.filter { $0.group == "more" }
        for issue in chosen {
            add(courses.first { $0.issue == issue })
            if !commands.isEmpty { nodes.append(.command(commands.removeFirst())) }
        }
        for course in courses where course.kind == .program { add(course) }
        for (index, command) in commands.enumerated() {
            nodes.append(.command(command))
            if index % 3 == 2, let course = courses.first(where: { $0.kind == .troubleshooting && !used.contains($0.id) }) {
                add(course)
            }
        }
        for course in courses where course.kind != .game { add(course) }
        for course in courses where course.kind == .game { add(course) }
        return nodes
    }
}
