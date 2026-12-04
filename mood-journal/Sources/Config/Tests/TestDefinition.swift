import Foundation

/// Everything about one test or quiz: the card, the detail page, the questions and the outcomes.
struct TestDefinition: Identifiable {
    let id: String
    let title: String
    /// Two lines on a card.
    let summary: String
    /// The detail page's full description.
    let about: String
    let kind: TestKind
    let cover: String
    let minutes: Int
    let tags: [String]
    let benefits: [String]
    let style: AnswerStyle
    let questions: [TestQuestion]
    let scoring: TestScoring
    let outcomes: [TestOutcome]

    var isFree: Bool { PaywallConfig.freeTests.contains(id) }

    func outcome(for answers: [Int]) -> TestOutcome {
        let fallback = outcomes[0]
        switch scoring {
        case .bands(let bands):
            let maxTotal = questions.reduce(0) { total, question in
                total + (question.options.isEmpty ? 4 : (question.options.map(\.value).max() ?? 0))
            }
            let total = zip(questions, answers).reduce(0) { $0 + ($1.1 >= 0 ? $1.0.value(of: $1.1) : 0) }
            let share = maxTotal > 0 ? Double(total) / Double(maxTotal) : 0
            let id = bands.first { share <= $0.upTo }?.outcomeID ?? bands.last?.outcomeID
            return outcomes.first { $0.id == id } ?? fallback
        case .dominant:
            var counts: [String: Int] = [:]
            for (question, answer) in zip(questions, answers) where question.options.indices.contains(answer) {
                if let key = question.options[answer].key { counts[key, default: 0] += 1 }
            }
            let best = outcomes.max { (counts[$0.id] ?? 0) < (counts[$1.id] ?? 0) }
            let top = counts.values.max() ?? 0
            return outcomes.first { (counts[$0.id] ?? 0) == top } ?? best ?? fallback
        case .axes(let pairs):
            var scores: [String: Int] = [:]
            for (question, answer) in zip(questions, answers) where answer >= 0 {
                if let key = question.key { scores[key, default: 0] += answer - 2 }
            }
            let id = pairs.map { (scores[$0.0] ?? 0) >= (scores[$0.1] ?? 0) ? $0.0 : $0.1 }.joined()
            return outcomes.first { $0.id == id } ?? fallback
        }
    }
}
