import Foundation

/// The onboarding quiz: 22 steps, then the paywall as the 23rd, in the order of the reference
/// flow. Edit the words freely; keep the ids, because `Profile` reads the answers by id.
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(id: "welcome", title: "Welcome to \(AppConfig.name)", subtitle: "A calmer, brighter face in a few minutes a day", kind: .welcome),
        OnboardingStep(id: Profile.Key.lookYounger, title: "Would you like to look fresher in a natural, healthy way?", kind: .yesNo(art: Art.miraHug)),
        OnboardingStep(id: Profile.Key.areas, title: "Which areas do you want to work on?", kind: .areas),
        OnboardingStep(id: Profile.Key.goal, title: "What's your face yoga goal?", kind: .goal),
        OnboardingStep(id: Profile.Key.skinType, title: "What's your skin type?", kind: .single([
            OnboardingOption(id: "oily", title: "Oily", symbol: "drop.fill", icon: "ic-oily", tint: .butter),
            OnboardingOption(id: "dry", title: "Dry", symbol: "leaf", icon: "ic-dry", tint: .peach),
            OnboardingOption(id: "combination", title: "Combination", symbol: "circle.lefthalf.filled", icon: "ic-combination", tint: .sage),
            OnboardingOption(id: "normal", title: "Normal", symbol: "checkmark.circle", icon: "ic-normal-skin", tint: .sky),
            OnboardingOption(id: "unsure", title: "I'm not sure", symbol: "questionmark.circle", icon: "ic-unsure", tint: .blush),
        ])),
        OnboardingStep(id: Profile.Key.makeup, title: "Do you wear make-up?", kind: .single([
            OnboardingOption(id: "daily", title: "Almost every day", symbol: "sparkles", icon: "ic-lipstick", tint: .blush),
            OnboardingOption(id: "weekly", title: "Several times a week", symbol: "calendar", icon: "ic-compact", tint: .peach),
            OnboardingOption(id: "sometimes", title: "Occasionally", symbol: "clock", icon: "ic-mascara", tint: .butter),
            OnboardingOption(id: "never", title: "I don't wear make-up", symbol: "face.smiling", icon: "ic-cotton", tint: .sage),
        ])),
        OnboardingStep(id: Profile.Key.wrinkles, title: "Do you see lines when your face is relaxed?", kind: .single([
            OnboardingOption(id: "yes", title: "Yes", symbol: "water.waves", icon: "ic-lines-forehead", tint: .peach),
            OnboardingOption(id: "eyes", title: "Yes, but only around the eyes", symbol: "eye", icon: "ic-lines-eye", tint: .sky),
            OnboardingOption(id: "few", title: "Maybe, only a few", symbol: "minus", icon: "ic-lines-few", tint: .butter),
            OnboardingOption(id: "no", title: "No", symbol: "face.smiling", icon: "ic-smooth", tint: .sage),
        ])),
        OnboardingStep(id: Profile.Key.concerns, title: "Do any of these bother you?", kind: .multi([
            OnboardingOption(id: "acne", title: "Acne and pimples", symbol: "circle.grid.3x3", icon: "ic-acne", tint: .blush),
            OnboardingOption(id: "redness", title: "Redness", symbol: "thermometer.medium", icon: "ic-redness", tint: .peach),
            OnboardingOption(id: "puffiness", title: "Puffiness", symbol: "cloud", icon: "ic-puffy", tint: .sky),
            OnboardingOption(id: "laughter", title: "Laughter lines", symbol: "mouth", icon: "ic-smile-lines", tint: .butter),
            OnboardingOption(id: "none", title: "None of the above", symbol: "face.smiling", icon: "ic-happy", tint: .sage, isExclusive: true),
        ])),
        OnboardingStep(id: Profile.Key.routine, title: "Do you have a daily skincare routine?", kind: .single([
            OnboardingOption(id: "both", title: "Yes, morning and evening", symbol: "sun.and.horizon", icon: "ic-sun-moon", tint: .butter),
            OnboardingOption(id: "morning", title: "Only a morning routine", symbol: "sun.max", icon: "ic-sunrise", tint: .peach),
            OnboardingOption(id: "evening", title: "Only an evening routine", symbol: "moon.stars", icon: "ic-moon", tint: .sky),
            OnboardingOption(id: "rarely", title: "I rarely do skincare", symbol: "drop", icon: "ic-pump", tint: .sage),
        ])),
        OnboardingStep(id: Profile.Key.name, title: "What would you like us to call you?", kind: .name),
        OnboardingStep(id: Profile.Key.age, title: "How old are you?", kind: .age),
        OnboardingStep(id: Profile.Key.gender, title: "Which gender identity do you prefer?", subtitle: "Select the option that best represents you.", kind: .single([
            OnboardingOption(id: "woman", title: "Woman", art: Art.after(1), tint: .blush),
            OnboardingOption(id: "man", title: "Man", art: Art.after(3), tint: .sky),
            OnboardingOption(id: "non-binary", title: "Non-binary", symbol: "person.fill", tint: .sage),
        ])),
        OnboardingStep(id: "photoIntro", title: "You're in good hands with \(AppConfig.name)", subtitle: "Take a Day 1 photo now and you'll be able to see your own progress later. It never leaves this phone.", kind: .photoIntro),
        OnboardingStep(id: "photo", title: "Position your face within the frame.", kind: .photo),
        OnboardingStep(id: "celebrate", title: "Great choice, {name}. You've started.", kind: .celebrate),
        OnboardingStep(id: "facts", title: "Wake up your facial muscles with simple, guided exercises", kind: .facts),
        OnboardingStep(id: "reach", title: "Your goals are within reach.", subtitle: "A little, most days: that is how face yoga works.", kind: .reach),
        OnboardingStep(id: "testimonials", title: "Small routines, kept up, change how you feel in your skin", kind: .testimonials),
        OnboardingStep(id: "wantFresh", title: "Do you want to look fresher?", kind: .scene(art: Art.scenePark)),
        OnboardingStep(id: "wantLines", title: "Do you want to soften fine lines?", kind: .scene(art: Art.sceneHome)),
        OnboardingStep(id: "wantWellbeing", title: "Do you want to feel better with \(AppConfig.name)?", kind: .scene(art: Art.sceneRun)),
        OnboardingStep(id: "loader", title: "Generating", kind: .loader),
    ]

    /// The first and last steps that show the progress line (the quiz and profile questions).
    static let progressRange = 1...11

    static let loaderLines = [
        "Reading your skin answers",
        "Reviewing your skincare routine",
        "Matching routines to your goal",
        "Building your personal programme",
    ]

    static let reachLabels = ["Today", "Day 7", "Day 21"]
    static let reachBody = "Face yoga works the muscles under the skin and gets you to slow down for a few minutes. Take the same photo each week and judge by your own pictures."
}
