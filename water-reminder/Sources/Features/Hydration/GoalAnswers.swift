import Foundation

/// The four answers behind the goal, read from and written to `AppModel.answers`.
struct GoalAnswers: Equatable {
    var sex: Sex?
    var weightKg: Int?
    var activity: Activity?
    var weather: Weather?

    init(sex: Sex? = nil, weightKg: Int? = nil, activity: Activity? = nil, weather: Weather? = nil) {
        self.sex = sex
        self.weightKg = weightKg
        self.activity = activity
        self.weather = weather
    }

    init(_ answers: [String: String]) {
        sex = answers[Keys.sex].flatMap(Sex.init)
        weightKg = answers[Keys.weight].flatMap { Int($0) }
        activity = answers[Keys.activity].flatMap(Activity.init)
        weather = answers[Keys.weather].flatMap(Weather.init)
    }

    /// The weight in one unit or the other, for a control that counts in it. Kept in kilograms.
    var kilograms: Int {
        get { weightKg ?? GoalMath.defaultWeightKg }
        set { weightKg = newValue }
    }
    var pounds: Int {
        get { GoalMath.lbs(fromKg: kilograms) }
        set {
            let kg = GoalMath.kg(fromLbs: newValue)
            // One pound is less than one kilogram: a step that would change nothing goes one further.
            weightKg = kg == kilograms && newValue != pounds ? kg + (newValue > pounds ? 1 : -1) : kg
        }
    }

    var isComplete: Bool { sex != nil && weightKg != nil && activity != nil && weather != nil }

    var dictionary: [String: String] {
        var result: [String: String] = [:]
        result[Keys.sex] = sex?.rawValue
        result[Keys.weight] = weightKg.map(String.init)
        result[Keys.activity] = activity?.rawValue
        result[Keys.weather] = weather?.rawValue
        return result
    }

    enum Keys {
        static let sex = "sex"
        static let weight = "weightKg"
        static let activity = "activity"
        static let weather = "weather"
    }
}
