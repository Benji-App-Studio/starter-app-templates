import Foundation

/// The daily goal from the quiz: about 33 ml per kilogram (31 for women), extra for pregnancy,
/// breastfeeding, activity and heat, rounded to 10 ml and kept between 1 and 6 litres.
/// Before the quiz is done the common 2 litre goal applies.
enum GoalMath {
    static let commonGoalMl = 2000
    static let minGoalMl = 1000
    static let maxGoalMl = 6000
    static let defaultWeightKg = 70
    static let weightRangeKg = 30...200

    static func recommendedGoalMl(_ answers: GoalAnswers) -> Int {
        guard answers.isComplete else { return commonGoalMl }
        let kg = answers.weightKg ?? defaultWeightKg
        var ml = kg * (answers.sex == .male || answers.sex == .unspecified ? 33 : 31)
        switch answers.sex {
        case .pregnant: ml += 300
        case .breastfeeding: ml += 700
        default: break
        }
        switch answers.activity {
        case .medium: ml += 350
        case .high: ml += 700
        default: break
        }
        switch answers.weather {
        case .hot: ml += 500
        case .warm: ml += 250
        case .cold: ml -= 150
        default: break
        }
        return clamp(Int((Double(ml) / 10).rounded()) * 10)
    }

    static func clamp(_ ml: Int) -> Int {
        min(maxGoalMl, max(minGoalMl, ml))
    }

    static func lbs(fromKg kg: Int) -> Int { Int((Double(kg) * 2.20462).rounded()) }
    static func kg(fromLbs lbs: Int) -> Int { Int((Double(lbs) / 2.20462).rounded()) }
}
