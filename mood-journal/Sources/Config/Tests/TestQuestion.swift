import Foundation

/// One question. Likert questions have no written options: the five steps score 0 to 4, flipped
/// when `reversed`, and count toward `key` when the test is scored by axes.
struct TestQuestion: Hashable {
    let text: String
    var options: [TestOption] = []
    var key: String?
    var reversed = false

    static func agree(_ text: String, key: String? = nil, reversed: Bool = false) -> TestQuestion {
        TestQuestion(text: text, key: key, reversed: reversed)
    }

    static func choose(_ text: String, _ options: [TestOption]) -> TestQuestion {
        TestQuestion(text: text, options: options)
    }

    /// The score of an answer index for total-based scoring.
    func value(of index: Int) -> Int {
        if options.isEmpty { return reversed ? 4 - index : index }
        return options.indices.contains(index) ? options[index].value : 0
    }

    func optionCount(style: AnswerStyle) -> Int {
        style == .likert ? AnswerStyle.likertLabels.count : options.count
    }
}
