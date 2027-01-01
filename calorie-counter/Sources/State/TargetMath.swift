import Foundation

/// How the answers become the calories of a day: Mifflin-St Jeor resting energy from sex, age, height and
/// weight, times an activity factor, plus or minus what the goal and the pace ask for. Reads the question
/// ids in `QuizSteps`; change both together.
enum TargetMath {
    static let maximum = 4000
    private static let fallback = 2000

    /// The lowest goal the app suggests or accepts: 1,200 for women, 1,500 for men, in between otherwise.
    static func minimum(_ answers: QuizAnswers) -> Int {
        switch answers.gender {
        case "female": 1200
        case "male": 1500
        default: 1350
        }
    }

    /// Calories used on a normal day.
    static func maintenance(_ answers: QuizAnswers) -> Int {
        guard let weight = answers.weightKg, let height = answers.heightCm, let age = answers.age else { return fallback }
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

    /// Negative to lose, positive to gain, 0 when the plan keeps the weight.
    static func adjustment(_ answers: QuizAnswers) -> Int {
        guard !answers.care.keepsWeight else { return 0 }
        return switch answers.goal {
        case .lose: [-300, -500, -700][answers.pace]
        case .recomp: [-150, -250, -350][answers.pace]
        case .muscle: [200, 300, 400][answers.pace]
        case .healthy: 0
        }
    }

    static func suggestedTarget(_ answers: QuizAnswers) -> Int {
        let exact = Double(maintenance(answers) + adjustment(answers))
        return min(maximum, max(minimum(answers), Int((exact / 10).rounded()) * 10))
    }

    /// 25 / 45 / 30 percent of the calories from protein, carbs and fat; 14 g of fibre for each 1,000.
    static func macroTargets(calories: Int) -> Macros {
        let kcal = Double(calories)
        return Macros(protein: (kcal * 0.25 / 4).rounded(), carbs: (kcal * 0.45 / 4).rounded(),
                      fat: (kcal * 0.3 / 9).rounded(), fiber: (kcal / 1000 * 14).rounded())
    }

    /// The lowest weight that is still healthy for the height (BMI 18.5). The target question stops there.
    static func lowestHealthyWeight(heightCm: Double) -> Double {
        18.5 * pow(heightCm / 100, 2)
    }
}
