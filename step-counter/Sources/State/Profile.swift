import Foundation
import Observation

/// Who is walking and what they aim for. Kept in UserDefaults; every screen reads it from the environment.
@Observable
final class Profile {
    var name: String { didSet { defaults.set(name, forKey: Keys.name) } }
    var tint: AvatarTint { didSet { defaults.set(tint.rawValue, forKey: Keys.tint) } }
    var sex: Sex { didSet { defaults.set(sex.rawValue, forKey: Keys.sex) } }
    var birthYear: Int { didSet { defaults.set(birthYear, forKey: Keys.birthYear) } }
    var weightKg: Double { didSet { defaults.set(weightKg, forKey: Keys.weight) } }
    var heightCm: Double { didSet { defaults.set(heightCm, forKey: Keys.height) } }
    var units: UnitSystem { didSet { defaults.set(units.rawValue, forKey: Keys.units) } }
    var mainGoal: MainGoal? { didSet { defaults.set(mainGoal?.rawValue, forKey: Keys.mainGoal) } }
    var stepGoal: Int { didSet { defaults.set(stepGoal, forKey: Keys.stepGoal) } }
    var calorieGoalOn: Bool { didSet { defaults.set(calorieGoalOn, forKey: Keys.calorieGoalOn) } }
    var calorieGoal: Int { didSet { defaults.set(calorieGoal, forKey: Keys.calorieGoal) } }
    var distanceGoalOn: Bool { didSet { defaults.set(distanceGoalOn, forKey: Keys.distanceGoalOn) } }
    /// Stored in kilometers whatever the unit system.
    var distanceGoalKm: Double { didSet { defaults.set(distanceGoalKm, forKey: Keys.distanceGoal) } }
    var weightGoalKg: Double? { didSet { defaults.set(weightGoalKg, forKey: Keys.weightGoal) } }
    var weekStartsMonday: Bool { didSet { defaults.set(weekStartsMonday, forKey: Keys.weekStart) } }
    var healthEnabled: Bool { didSet { defaults.set(healthEnabled, forKey: Keys.health) } }
    var reminderOn: Bool { didSet { defaults.set(reminderOn, forKey: Keys.reminderOn) } }
    /// Minutes after midnight.
    var reminderMinute: Int { didSet { defaults.set(reminderMinute, forKey: Keys.reminderMinute) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        name = defaults.string(forKey: Keys.name) ?? ""
        tint = AvatarTint(rawValue: defaults.integer(forKey: Keys.tint)) ?? .sunrise
        sex = Sex(rawValue: defaults.string(forKey: Keys.sex) ?? "") ?? .other
        birthYear = defaults.object(forKey: Keys.birthYear) as? Int ?? Defaults.birthYear
        weightKg = defaults.object(forKey: Keys.weight) as? Double ?? Defaults.weightKg
        heightCm = defaults.object(forKey: Keys.height) as? Double ?? Defaults.heightCm
        units = UnitSystem(rawValue: defaults.string(forKey: Keys.units) ?? "")
            ?? (Locale.current.measurementSystem == .us ? .imperial : .metric)
        mainGoal = MainGoal(rawValue: defaults.string(forKey: Keys.mainGoal) ?? "")
        stepGoal = defaults.object(forKey: Keys.stepGoal) as? Int ?? Defaults.stepGoal
        calorieGoalOn = defaults.bool(forKey: Keys.calorieGoalOn)
        calorieGoal = defaults.object(forKey: Keys.calorieGoal) as? Int ?? Defaults.calorieGoal
        distanceGoalOn = defaults.bool(forKey: Keys.distanceGoalOn)
        distanceGoalKm = defaults.object(forKey: Keys.distanceGoal) as? Double ?? Defaults.distanceGoalKm
        weightGoalKg = defaults.object(forKey: Keys.weightGoal) as? Double
        weekStartsMonday = defaults.object(forKey: Keys.weekStart) as? Bool ?? true
        healthEnabled = defaults.bool(forKey: Keys.health)
        reminderOn = defaults.bool(forKey: Keys.reminderOn)
        reminderMinute = defaults.object(forKey: Keys.reminderMinute) as? Int ?? Defaults.reminderMinute
    }

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Walker" : trimmed
    }

    var initial: String { String(displayName.prefix(1)).uppercased() }

    /// Step length from height, the usual 41.5 % rule.
    var strideMeters: Double { heightCm * 0.415 / 100 }

    /// Whole kilograms or pounds, for pickers.
    var weightInUnits: Int {
        get { units == .metric ? Int(weightKg.rounded()) : Int((weightKg * 2.204_62).rounded()) }
        set { weightKg = units == .metric ? Double(newValue) : Double(newValue) / 2.204_62 }
    }

    /// Weight in tenths of a kilogram or pound, so the two-wheel picker can set 72.4 kg exactly.
    var weightTenths: Int {
        get {
            let tenths = Int(((units == .metric ? weightKg : weightKg * 2.204_62) * 10).rounded())
            return min(weightTenthsRange.upperBound, max(weightTenthsRange.lowerBound, tenths))
        }
        set { weightKg = units == .metric ? Double(newValue) / 10 : Double(newValue) / 10 / 2.204_62 }
    }

    /// The whole-number wheel of the weight picker.
    var weightWhole: Int {
        get { weightTenths / 10 }
        set { weightTenths = newValue * 10 + weightDecimal }
    }

    /// The tenths wheel of the weight picker.
    var weightDecimal: Int {
        get { weightTenths % 10 }
        set { weightTenths = weightWhole * 10 + newValue }
    }

    var weightWholeRange: ClosedRange<Int> { units == .metric ? 30...250 : 66...550 }

    private var weightTenthsRange: ClosedRange<Int> {
        weightWholeRange.lowerBound * 10...weightWholeRange.upperBound * 10 + 9
    }

    var heightRange: ClosedRange<Int> { units == .metric ? 120...220 : 48...86 }

    /// Centimeters, or whole inches in imperial, for pickers.
    var heightInUnits: Int {
        get { units == .metric ? Int(heightCm.rounded()) : Int((heightCm / 2.54).rounded()) }
        set { heightCm = units == .metric ? Double(newValue) : Double(newValue) * 2.54 }
    }

    var bmi: Double { weightKg / pow(heightCm / 100, 2) }

    /// The reminder time as a date today, for a time picker.
    var reminderTime: Date {
        get { Calendar.current.date(byAdding: .minute, value: reminderMinute, to: Calendar.current.startOfDay(for: .now)) ?? .now }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            reminderMinute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }

    /// Back to first launch. Used by Reset and by Delete all data.
    func reset() {
        for key in Keys.all { defaults.removeObject(forKey: key) }
        name = ""
        tint = .sunrise
        sex = .other
        birthYear = Defaults.birthYear
        weightKg = Defaults.weightKg
        heightCm = Defaults.heightCm
        mainGoal = nil
        stepGoal = Defaults.stepGoal
        calorieGoalOn = false
        calorieGoal = Defaults.calorieGoal
        distanceGoalOn = false
        distanceGoalKm = Defaults.distanceGoalKm
        weightGoalKg = nil
        weekStartsMonday = true
        healthEnabled = false
        reminderOn = false
        reminderMinute = Defaults.reminderMinute
    }

    enum Defaults {
        static let birthYear = 1992
        static let weightKg = 72.0
        static let heightCm = 172.0
        static let stepGoal = 8_000
        static let calorieGoal = 300
        static let distanceGoalKm = 5.0
        static let reminderMinute = 18 * 60
        static let stepGoalRange = 1_000...40_000
        static let stepGoalStep = 500
    }

    private enum Keys {
        static let name = "profile.name"
        static let tint = "profile.tint"
        static let sex = "profile.sex"
        static let birthYear = "profile.birthYear"
        static let weight = "profile.weightKg"
        static let height = "profile.heightCm"
        static let units = "profile.units"
        static let mainGoal = "profile.mainGoal"
        static let stepGoal = "profile.stepGoal"
        static let calorieGoalOn = "profile.calorieGoalOn"
        static let calorieGoal = "profile.calorieGoal"
        static let distanceGoalOn = "profile.distanceGoalOn"
        static let distanceGoal = "profile.distanceGoalKm"
        static let weightGoal = "profile.weightGoalKg"
        static let weekStart = "profile.weekStartsMonday"
        static let health = "profile.healthEnabled"
        static let reminderOn = "profile.reminderOn"
        static let reminderMinute = "profile.reminderMinute"
        static let all = [name, tint, sex, birthYear, weight, height, units, mainGoal, stepGoal, calorieGoalOn,
                          calorieGoal, distanceGoalOn, distanceGoal, weightGoal, weekStart, health, reminderOn, reminderMinute]
    }
}
