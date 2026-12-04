import Foundation
import SwiftData

/// Progress through one test: the answers so far, and the outcome once finished. Retaking a test
/// starts a new record; the latest finished one is the result shown.
@Model
final class TestRecord {
    var id: UUID = UUID()
    var testID: String = ""
    /// One entry per question: the chosen option index, or -1 while unanswered.
    var answers: [Int] = []
    var startedAt: Date = Date.now
    var completedAt: Date?
    var outcomeID: String?

    init(testID: String, questionCount: Int) {
        self.testID = testID
        self.answers = Array(repeating: -1, count: questionCount)
    }

    var answeredCount: Int { answers.filter { $0 >= 0 }.count }
    var isComplete: Bool { completedAt != nil }
    /// The first unanswered question, where "Continue" picks up.
    var resumeIndex: Int { answers.firstIndex(of: -1) ?? max(answers.count - 1, 0) }
}
