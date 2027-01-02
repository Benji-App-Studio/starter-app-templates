import Foundation

/// The one number about energy that the kitchen can show. It is an estimate from a standard formula and is called that.
nonisolated enum BodyMath {
    /// Nil until height, weight and birthday are known. With care there is no number at all.
    static func dailyEnergy(_ profile: Profile, weightKg: Double?) -> Int? {
        guard !profile.needsCare, let heightCm = profile.heightCm, let age = profile.age, let weight = weightKg ?? profile.startWeightKg else { return nil }
        let maintenance = restingEnergy(weightKg: weight, heightCm: heightCm, age: age, gender: profile.gender) * factor(profile.activity)
        let wantsLess = profile.targetKg.map { $0 < weight - 0.5 } ?? false
        return max(1500, Int((maintenance - (wantsLess ? 300 : 0)) / 50) * 50)
    }

    /// Mifflin–St Jeor, in kcal a day.
    static func restingEnergy(weightKg: Double, heightCm: Double, age: Int, gender: String?) -> Double {
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(age)
        switch gender {
        case "male": return base + 5
        case "female": return base - 161
        default: return base - 78
        }
    }

    private static func factor(_ activity: String) -> Double {
        switch activity {
        case "low": 1.2
        case "most": 1.55
        case "athlete": 1.725
        default: 1.375
        }
    }

    static let poundsPerKilogram = 2.20462
    static let centimetersPerInch = 2.54
}
