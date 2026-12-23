import Foundation
import SwiftData

/// One completed self-check.
@Model
final class TestResult {
    var testID: String = ""
    var score: Int = 0
    var maxScore: Int = 0
    var takenAt: Date = Date.now

    init(testID: String, score: Int, maxScore: Int, takenAt: Date = .now) {
        self.testID = testID
        self.score = score
        self.maxScore = maxScore
        self.takenAt = takenAt
    }

    var test: SelfTest? { TestLibrary.test(testID) }
}
