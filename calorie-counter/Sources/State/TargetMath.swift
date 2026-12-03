import Foundation

/// How the quiz answers become a daily calorie target: Mifflin-St Jeor resting energy from sex, age,
/// height and weight, times an activity factor from "active or seated" and workout frequency, plus a
/// goal adjustment set by the pace. Reads the step ids in `QuizSteps`; change both together.
enum TargetMath {
    static let minimum = 1200
    static let maximum = 4000
    static let step = 10
    private static let fallback = 2000

    static func clamp(_ value: Int) -> Int {
        let stepped = Int((Double(value) / Double(step)).rounded()) * step
        return min(maximum, max(minimum, stepped))
    }

    /// Calories burned on a typical day.
    static func maintenance(_ answers: QuizAnswers) -> Int {
        guard let weight = answers.weightKg, let height = answers.heightCm, let age = answers.age else {
            return fallback
        }
        let sexTerm: Double = switch answers.gender {
        case "male": 5
        case "female": -161
        default: -78
        }
        let resting = 10 * weight + 6.25 * height - 5 * Double(age) + sexTerm
        let base = answers["active"] == "active" ? 1.45 : 1.3
        let workouts: Double = switch answers["workouts"] {
        case "6-7": 0.2
        case "3-5": 0.12
        case "1-2": 0.05
        default: 0
        }
        return Int(resting * (base + workouts))
    }

    /// Negative to lose, positive to gain.
    static func adjustment(_ answers: QuizAnswers) -> Int {
        let pace = min(2, max(0, answers.pace))
        return switch answers.goal {
        case .lose: [-300, -500, -700][pace]
        case .recomp: [-150, -250, -350][pace]
        case .muscle: [200, 300, 400][pace]
        case .healthy: 0
        }
    }

    static func suggestedTarget(_ answers: QuizAnswers) -> Int {
        clamp(maintenance(answers) + adjustment(answers))
    }

    /// 25 / 45 / 30 split of protein, carbs and fat (4, 4 and 9 kcal per gram), fibre 14 g per 1,000 kcal.
    static func macroTargets(calories: Int) -> Macros {
        let kcal = Double(calories)
        return Macros(
            protein: (kcal * 0.25 / 4).rounded(),
            carbs: (kcal * 0.45 / 4).rounded(),
            fat: (kcal * 0.3 / 9).rounded(),
            fiber: (kcal / 1000 * 14).rounded()
        )
    }
}
