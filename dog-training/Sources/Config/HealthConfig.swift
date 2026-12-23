import Foundation

/// The options on the daily health check. The check is the owner's own record, not advice.
enum HealthConfig {
    static let moods: [OnboardingOption] = [
        OnboardingOption(id: "happy", title: "Happy", symbol: "sun.max.fill"),
        OnboardingOption(id: "calm", title: "Calm", symbol: "leaf.fill"),
        OnboardingOption(id: "anxious", title: "Anxious", symbol: "cloud.fill"),
        OnboardingOption(id: "tired", title: "Tired", symbol: "moon.zzz.fill"),
        OnboardingOption(id: "grumpy", title: "Grumpy", symbol: "cloud.bolt.fill"),
    ]
    static let activity: [OnboardingOption] = [
        OnboardingOption(id: "low", title: "Low"),
        OnboardingOption(id: "normal", title: "Normal"),
        OnboardingOption(id: "high", title: "High"),
    ]
    static let symptoms: [OnboardingOption] = [
        OnboardingOption(id: "none", title: "None"),
        OnboardingOption(id: "vomiting", title: "Vomiting"),
        OnboardingOption(id: "diarrhea", title: "Diarrhea"),
        OnboardingOption(id: "coughing", title: "Coughing"),
        OnboardingOption(id: "sneezing", title: "Sneezing"),
        OnboardingOption(id: "itching", title: "Itching"),
        OnboardingOption(id: "limping", title: "Limping"),
        OnboardingOption(id: "lowAppetite", title: "Low appetite"),
        OnboardingOption(id: "thirst", title: "Very thirsty"),
        OnboardingOption(id: "lethargy", title: "Unusually sleepy"),
    ]
    static let feeding: [OnboardingOption] = [
        OnboardingOption(id: "all", title: "Ate it all"),
        OnboardingOption(id: "some", title: "Ate some"),
        OnboardingOption(id: "none", title: "Didn't eat"),
    ]
    static let disclaimer = "This log is for your own notes and is not veterinary advice. If you're worried about your dog's health, contact your vet."
}
