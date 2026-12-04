import Foundation

/// The numbers onboarding and the Profile tab show. Every figure is an estimate from a standard
/// formula and is labelled that way on screen; nothing here is advice.
nonisolated enum BodyMath {
    static func bmi(weightKg: Double, heightCm: Double) -> Double {
        let meters = heightCm / 100
        guard meters > 0 else { return 0 }
        return weightKg / (meters * meters)
    }

    static func bmiBand(_ bmi: Double) -> BMIBand {
        switch bmi {
        case ..<18.5: .under
        case ..<25: .normal
        case ..<30: .over
        default: .high
        }
    }

    /// Mifflin–St Jeor resting energy, in kcal a day.
    static func bmr(weightKg: Double, heightCm: Double, age: Int, gender: String) -> Double {
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(age)
        switch gender {
        case "male": return base + 5
        case "female": return base - 161
        default: return base - 78
        }
    }

    /// A daily energy target: maintenance minus a gentle deficit when the goal is lower, never
    /// below 1,200 kcal.
    static func dailyTarget(profile: Profile) -> Int {
        let maintenance = bmr(weightKg: profile.startWeightKg, heightCm: profile.heightCm, age: profile.age, gender: profile.gender) * profile.activityFactor
        let deficit = profile.targetKg < profile.startWeightKg && !profile.isPregnantOrNursing ? 400.0 : 0
        return max(1200, Int((maintenance - deficit) / 10) * 10)
    }

    /// Weeks to the goal at about 0.5 kg a week, at least four.
    static func weeksToGoal(from start: Double, to target: Double) -> Int {
        let difference = abs(start - target)
        return max(4, Int((difference / 0.5).rounded(.up)))
    }

    static func goalDate(from start: Double, to target: Double, now: Date = .now) -> Date {
        Calendar.current.date(byAdding: .weekOfYear, value: weeksToGoal(from: start, to: target), to: now) ?? now
    }

    static let poundsPerKilogram = 2.20462
    static let centimetersPerInch = 2.54
}
