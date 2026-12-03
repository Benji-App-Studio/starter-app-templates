import Foundation

/// The "You'll be X by <date>" screens. One function of the answers; each update along the quiz
/// moves the date a little earlier, as more answers make the plan more specific.
enum Prediction {
    /// Kilograms per week at each pace.
    private static let loseRate = [0.35, 0.55, 0.8]
    private static let gainRate = [0.15, 0.25, 0.35]
    private static let updateFactor = [1.0, 0.96, 0.92, 0.88]

    static func weeks(_ answers: QuizAnswers) -> Double {
        let pace = min(2, max(0, answers.pace))
        guard let weight = answers.weightKg, let target = answers.targetKg, abs(weight - target) >= 0.5 else {
            return 6
        }
        let rate = target < weight ? loseRate[pace] : gainRate[pace]
        return max(3, abs(weight - target) / rate)
    }

    static func goalDate(_ answers: QuizAnswers, update: Int, from start: Date = .now) -> Date {
        let factor = updateFactor[min(max(update, 0), updateFactor.count - 1)]
        let days = Int((weeks(answers) * 7 * factor).rounded())
        return Calendar.current.date(byAdding: .day, value: days, to: start) ?? start
    }

    /// "You'll be 50 kg by", "You'll reach 70 kg by", or "You'll feel your best by".
    static func headline(_ answers: QuizAnswers) -> String {
        guard answers.goal.asksTargetWeight, let target = answers.targetKg else { return "You'll feel your best by" }
        return answers.goal == .muscle
            ? "You'll reach \(answers.weightText(target)) by"
            : "You'll be \(answers.weightText(target)) by"
    }

    /// "You'll lose ~3 kg in 1 month", or a habit line when there is no weight change.
    static func monthLine(_ answers: QuizAnswers, update: Int) -> String {
        guard let weight = answers.weightKg, let target = answers.targetKg, abs(weight - target) >= 0.5 else {
            return "You'll build habits that last in 1 month"
        }
        let monthly = min(abs(weight - target), abs(weight - target) / weeks(answers) * 4.3 / updateFactor[min(update, 3)])
        let verb = target < weight ? "lose" : "gain"
        let amount = answers.imperial ? "\(Int((monthly * Units.poundsPerKilo).rounded())) lb" : "\(Int(monthly.rounded()).formatted()) kg"
        return "You'll \(verb) ~\(amount) in 1 month"
    }
}
