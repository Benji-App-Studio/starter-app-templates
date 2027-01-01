import Foundation

/// Moves through `QuizSteps.all` and skips pages whose `include` fails for the current answers.
enum QuizNavigator {
    static func next(after id: String, answers: QuizAnswers) -> String? {
        guard let index = index(of: id) else { return nil }
        return QuizSteps.all[(index + 1)...].first { $0.include(answers) }?.id
    }

    static func previous(before id: String, answers: QuizAnswers) -> String? {
        guard let index = index(of: id) else { return nil }
        return QuizSteps.all[..<index].last { $0.include(answers) }?.id
    }

    /// How far the quiz is, 0...1. Skipped pages count, so the icing never runs backwards after a "Yes".
    static func progress(at id: String) -> Double {
        Double(index(of: id) ?? 0) / Double(QuizSteps.all.count - 1)
    }

    static func index(of id: String) -> Int? {
        QuizSteps.all.firstIndex { $0.id == id }
    }

    /// Version 1 saved the place in its longer quiz as a number. The first page from there on that still
    /// exists is where that person goes on.
    static func step(savedIndex: Int) -> String {
        guard savedIndex > 0 else { return QuizSteps.all[0].id }
        return firstQuiz.dropFirst(savedIndex).first { QuizSteps.step($0) != nil } ?? "plan"
    }

    private static let firstQuiz = [
        "welcome", "carousel", "name", "goal", "heard", "reasons", "basics", "gender", "body", "target", "dietChart", "event", "eventDate",
        "lifestyle", "minutes", "diet", "conditions", "consent", "account", "loader", "quote", "prediction1", "environmentIntro", "home",
        "parent", "makeTime", "active", "money", "support", "buddy", "gotYourBack", "lifeEvents", "tried", "pastMethods", "lastAttempt",
        "prediction2", "together", "inviteAsk", "invite", "habitsIntro", "snacking", "triggers", "snackInfo", "dietState", "hardMeal",
        "hardWhy", "soda", "prediction3", "willing", "workouts", "workoutPlan", "fitness", "workoutDays", "science", "prediction4",
        "learning", "perfect", "factor", "success", "program", "guarantee",
    ]
}
