import Foundation

/// Moves through `QuizSteps.all`, skipping steps whose `include` fails for the current answers.
enum QuizNavigator {
    static var steps: [QuizStep] { QuizSteps.all }

    static func next(after index: Int, answers: QuizAnswers) -> Int? {
        var candidate = index + 1
        while candidate < steps.count {
            if steps[candidate].include(answers) { return candidate }
            candidate += 1
        }
        return nil
    }

    static func previous(before index: Int, answers: QuizAnswers) -> Int? {
        var candidate = index - 1
        while candidate >= 0 {
            if steps[candidate].include(answers), !steps[candidate].isAutomatic { return candidate }
            candidate -= 1
        }
        return nil
    }

    /// How far through its section the step is, 0...1. Every step of the section counts, shown or
    /// skipped, so a follow-up that a "Yes" adds never makes the bar step backwards.
    static func progress(at index: Int, answers: QuizAnswers) -> Double {
        guard let section = steps[index].section else { return 0 }
        let inSection = steps.indices.filter { steps[$0].section == section }
        guard let position = inSection.firstIndex(of: index), !inSection.isEmpty else { return 0 }
        return Double(position + 1) / Double(inSection.count + 1)
    }

    static func index(of id: String) -> Int? {
        steps.firstIndex { $0.id == id }
    }
}
