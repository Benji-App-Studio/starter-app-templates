import Foundation

/// Fills `{app}`, `{name}` and `{breed}` in onboarding copy.
enum OnboardingText {
    static func fill(_ text: String, dog: DogProfile) -> String {
        text
            .replacing("{app}", with: AppConfig.name)
            .replacing("{name}", with: dog.name)
            .replacing("{breed}", with: dog.breed)
    }
}
