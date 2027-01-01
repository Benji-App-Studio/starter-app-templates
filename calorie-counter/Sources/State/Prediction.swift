import Foundation

/// When the target weight is likely, worked out from the calories the plan really gives. One kilogram is
/// about 7,700 calories. Bodies differ, so the app shows a month, never a day.
enum Prediction {
    /// Kilograms a week, below 0 when losing. Nil when the plan does not move the weight.
    static func weeklyChange(_ answers: QuizAnswers, target: Int) -> Double? {
        guard let weight = answers.weightKg, let goal = answers.targetKg, abs(weight - goal) >= 0.5 else { return nil }
        let weekly = Double(target - TargetMath.maintenance(answers)) * 7 / 7700
        // A goal set by hand can point the other way; then there is no date.
        guard abs(weekly) >= 0.05, (weekly < 0) == (goal < weight) else { return nil }
        return weekly
    }

    static func goalDate(_ answers: QuizAnswers, target: Int, from weight: Double? = nil, start: Date) -> Date? {
        guard let weekly = weeklyChange(answers, target: target), let goal = answers.targetKg,
              let current = weight ?? answers.weightKg, (goal < current) == (weekly < 0) else { return nil }
        return Calendar.current.date(byAdding: .day, value: Int(((goal - current) / weekly * 7).rounded()), to: start)
    }
}
