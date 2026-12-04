import Foundation

/// Builds four keyed options in outcome order, so each quiz question reads as one line per answer.
enum QuizOptions {
    static func four(_ keys: [String], _ texts: [String]) -> [TestOption] {
        zip(texts, keys).map { TestOption(text: $0.0, key: $0.1) }
    }
}
