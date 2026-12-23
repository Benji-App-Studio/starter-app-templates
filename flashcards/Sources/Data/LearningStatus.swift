import SwiftUI

nonisolated enum LearningStatus: CaseIterable, Identifiable, Hashable {
    case notStudied, learning, mastered

    var id: Self { self }

    /// Fast review has no long-term schedule, so its groups are the last answer.
    func title(for algorithm: Algorithm) -> String {
        switch self {
        case .notStudied: "Not studied"
        case .learning: algorithm == .fast ? "Not quite" : "Learning"
        case .mastered: algorithm == .fast ? "Got it" : "Mastered"
        }
    }

    @MainActor var color: Color {
        switch self {
        case .notStudied: Theme.muted
        case .learning: Theme.warning
        case .mastered: Theme.success
        }
    }
}
