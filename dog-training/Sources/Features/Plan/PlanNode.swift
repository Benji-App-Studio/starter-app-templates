import Foundation

/// One stop on the plan path: a course, the pledges, or a command to train.
enum PlanNode: Hashable, Identifiable {
    case course(Course)
    case commitment
    case command(Command)

    var id: String {
        switch self {
        case .course(let course): "course-\(course.id)"
        case .commitment: "commitment"
        case .command(let command): "command-\(command.id)"
        }
    }

    var title: String {
        switch self {
        case .course(let course): course.title
        case .commitment: "Dog parent commitment"
        case .command(let command): command.title
        }
    }

    var pose: MascotPose {
        switch self {
        case .course(let course): course.pose
        case .commitment: .trophy
        case .command(let command): command.pose
        }
    }

    /// Open without a subscription: the welcome course, the essentials and the pledges.
    var isFree: Bool {
        switch self {
        case .course(let course): course.isFree
        case .commitment: true
        case .command: false
        }
    }

    func isDone(in progress: TrainingProgress) -> Bool {
        switch self {
        case .course(let course): progress.isDone(course)
        case .commitment: progress.pledged
        case .command(let command): progress.commands.contains(command.id)
        }
    }

    /// Lessons left, for the badge on the node.
    func remaining(in progress: TrainingProgress) -> Int {
        switch self {
        case .course(let course): course.lessons.count - progress.lessonsDone(in: course)
        case .commitment, .command: isDone(in: progress) ? 0 : 1
        }
    }
}
