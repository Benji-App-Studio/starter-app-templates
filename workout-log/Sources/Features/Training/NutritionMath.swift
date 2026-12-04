import Foundation

/// Body and calorie maths for the onboarding plan and the Nutrition tab. Mifflin–St Jeor for resting
/// energy, a multiplier by training days, 7,700 kcal per kg for the deficit or surplus.
enum NutritionMath {
    static let kcalPerKg = 7_700.0
    static let minimumCalories = 1_200.0

    static func bmi(weightKg: Double, heightCm: Double) -> Double {
        let metres = heightCm / 100
        return metres > 0 ? weightKg / (metres * metres) : 0
    }

    static func bmiLabel(_ bmi: Double) -> String {
        switch bmi {
        case ..<18.5: "underweight"
        case ..<25: "healthy"
        case ..<30: "above the healthy range"
        default: "well above the healthy range"
        }
    }

    static func restingCalories(_ profile: Profile) -> Double {
        let base = 10 * profile.weightKg + 6.25 * profile.heightCm - 5 * Double(profile.age)
        return base + (profile.sex == .female ? -161 : 5)
    }

    static func maintenanceCalories(_ profile: Profile) -> Double {
        let factor = switch profile.daysPerWeek {
        case ...1: 1.3
        case 2...3: 1.45
        case 4...5: 1.6
        default: 1.75
        }
        return restingCalories(profile) * factor
    }

    /// Weekly change in kg the plan aims for: negative to lose.
    static func weeklyChange(_ profile: Profile) -> Double {
        let delta = profile.targetKg - profile.weightKg
        return delta / Double(max(profile.paceWeeks, 1))
    }

    static func dailyCalories(_ profile: Profile) -> Int {
        let adjust = weeklyChange(profile) * kcalPerKg / 7
        let capped = max(min(adjust, 500), -1_000)
        return Int((max(maintenanceCalories(profile) + capped, minimumCalories) / 10).rounded() * 10)
    }

    /// Grams per day: protein from body weight, fat at a quarter of the calories, carbs the rest.
    static func macros(_ profile: Profile) -> (protein: Int, carbs: Int, fat: Int) {
        let calories = Double(dailyCalories(profile))
        let protein = (profile.weightKg * 1.8).rounded()
        let fat = (calories * 0.25 / 9).rounded()
        let carbs = max((calories - protein * 4 - fat * 9) / 4, 0).rounded()
        return (Int(protein), Int(carbs), Int(fat))
    }

    /// "Easy to achieve" while the plan stays under 0.5 kg a week of loss or 0.25 kg of gain.
    static func paceIsEasy(_ profile: Profile) -> Bool {
        let change = weeklyChange(profile)
        return change < 0 ? change >= -0.5 : change <= 0.25
    }

    static func goalDate(_ profile: Profile, from start: Date = .now) -> Date {
        Calendar.current.date(byAdding: .weekOfYear, value: profile.paceWeeks, to: start) ?? start
    }
}
