import SwiftUI

/// The page that closes each quiz section. Every number on it comes from the answers or the library; there are
/// no made-up statistics.
struct InterstitialStep: View {
    let page: OnboardingInterstitial
    let title: String
    let dog: DogProfile
    let onNext: () -> Void

    private var lessonCount: Int { Library.courses.reduce(0) { $0 + $1.lessons.count } }

    var body: some View {
        StepScaffold(title: title, subtitle: message, onNext: onNext) {
            switch page {
            case .goodCompany:
                EmptyView()
            case .progress:
                ProgressCurve(known: dog.knownCommands.count, total: Library.commands.count)
            case .almostReady:
                VStack(spacing: Theme.Spacing.sm) {
                    PlanFact(value: "\(dog.issues.count)",
                             label: dog.issues.count == 1 ? "behaviour goal in the plan" : "behaviour goals in the plan")
                    PlanFact(value: "\(dog.knownCommands.count)",
                             label: dog.knownCommands.count == 1 ? "command \(dog.name) already knows" : "commands \(dog.name) already knows")
                    PlanFact(value: "\(dog.dailyGoal)",
                             label: dog.dailyGoal == 1 ? "lesson or command a day, a few minutes each" : "lessons or commands a day, a few minutes each")
                }
                .card()
            }
        }
    }

    private var message: String {
        switch page {
        case .goodCompany:
            "\(AppConfig.name) has \(lessonCount) short lessons and \(Library.commands.count) commands. Next, tell us what \(dog.name) can do already."
        case .progress:
            "Short sessions add up. Each lesson takes a few minutes, and commands \(dog.name) already knows are marked as mastered."
        case .almostReady:
            "You can change \(dog.name)'s details later in the profile."
        }
    }
}
