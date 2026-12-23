import Foundation

nonisolated struct OnboardingStep: Identifiable, Hashable, Sendable {
    /// Also the key the answer is stored under in `AppModel.answers`.
    let id: String
    let kind: OnboardingStepKind
    /// What the mascot asks. "{app}" and "{mascot}" are filled in.
    var question = ""
    var canSkip = false

    var text: String {
        question
            .replacingOccurrences(of: "{app}", with: AppConfig.name)
            .replacingOccurrences(of: "{mascot}", with: AppConfig.mascotName)
    }

    /// Steps with a back arrow and the progress line.
    var showsHeader: Bool {
        switch kind {
        case .welcome, .preparing, .paywall, .offer: false
        default: true
        }
    }
}
