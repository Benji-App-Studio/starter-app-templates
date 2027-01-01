import Foundation

/// The daily goal from four answers: about 33 ml per kilogram (31 for women), extra for pregnancy,
/// breastfeeding, activity and heat, rounded to 10 ml and kept between 1 and 6 litres.
/// Before they are all given the common 2 litre goal applies.
enum GoalMath {
    static let commonGoalMl = 2000
    static let minGoalMl = 1000
    static let maxGoalMl = 6000
    static let defaultWeightKg = 70
    static let weightRangeKg = 30...200

    /// One line of the sum, as the plan shows it.
    struct Part: Identifiable {
        enum Kind { case weight, body, movement, weather }
        let id: Kind
        let ml: Int
    }

    /// What the goal is made of. Lines that add nothing are left out.
    static func parts(_ answers: GoalAnswers) -> [Part] {
        let perKg = answers.sex == .male || answers.sex == .unspecified || answers.sex == nil ? 33 : 31
        let extras: [Part] = [
            Part(id: .body, ml: answers.sex == .pregnant ? 300 : answers.sex == .breastfeeding ? 700 : 0),
            Part(id: .movement, ml: answers.activity == .high ? 700 : answers.activity == .medium ? 350 : 0),
            Part(id: .weather, ml: weatherMl(answers.weather)),
        ]
        return [Part(id: .weight, ml: (answers.weightKg ?? defaultWeightKg) * perKg)] + extras.filter { $0.ml != 0 }
    }

    private static func weatherMl(_ weather: Weather?) -> Int {
        switch weather {
        case .hot: 500
        case .warm: 250
        case .cold: -150
        default: 0
        }
    }

    static func recommendedGoalMl(_ answers: GoalAnswers) -> Int {
        guard answers.isComplete else { return commonGoalMl }
        let ml = parts(answers).reduce(0) { $0 + $1.ml }
        return clamp(Int((Double(ml) / 10).rounded()) * 10)
    }

    static func clamp(_ ml: Int) -> Int {
        min(maxGoalMl, max(minGoalMl, ml))
    }

    static func weightRange(in unit: WeightUnit) -> ClosedRange<Int> {
        unit == .kg ? weightRangeKg : lbs(fromKg: weightRangeKg.lowerBound)...lbs(fromKg: weightRangeKg.upperBound)
    }

    static func lbs(fromKg kg: Int) -> Int { Int((Double(kg) * 2.20462).rounded()) }
    static func kg(fromLbs lbs: Int) -> Int { Int((Double(lbs) / 2.20462).rounded()) }
}
