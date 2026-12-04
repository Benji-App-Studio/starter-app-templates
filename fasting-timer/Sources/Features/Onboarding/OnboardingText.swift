import Foundation

/// Fills `{app}`, `{name}`, `{target}`, `{loss}` and `{percent}` in onboarding copy.
enum OnboardingText {
    static func fill(_ text: String, profile: Profile) -> String {
        let loss = abs(profile.startWeightKg - profile.targetKg)
        let percent = profile.startWeightKg > 0 ? Int((loss / profile.startWeightKg * 100).rounded()) : 0
        return text
            .replacing("{app}", with: AppConfig.name)
            .replacing("{name}", with: profile.name)
            .replacing("{target}", with: Units.weight(profile.targetKg, metric: profile.usesMetric))
            .replacing("{loss}", with: Units.weight(loss, metric: profile.usesMetric))
            .replacing("{percent}", with: "\(percent)%")
    }
}
