import Foundation

/// The body weight the ranks divide by: the newest weigh-in, else the onboarding answer.
enum Bodyweight {
    static func current(_ entries: [BodyWeightEntry], profile: Profile) -> Double {
        entries.max { $0.date < $1.date }?.kg ?? profile.weightKg
    }
}
