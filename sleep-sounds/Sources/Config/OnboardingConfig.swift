import Foundation

/// The onboarding flow: a welcome, three questions, and the closing "Your night" step that
/// `NightPlanner` computes from the answers. Keep the question ids (`goal`, `sounds`,
/// `fallAsleepTime`) and option ids in step with `NightPlanner` when you edit the copy.
enum OnboardingConfig {
    static let welcomePoints: [WelcomePoint] = [
        WelcomePoint(symbol: "slider.horizontal.3", title: "Mix your own sound", body: "Rain, noise, waves and low tones, each at its own level."),
        WelcomePoint(symbol: "timer", title: "Fade to silence", body: "A sleep timer that lowers the mix slowly, then stops."),
        WelcomePoint(symbol: "chart.bar", title: "See your nights", body: "How long you listened and how you slept."),
    ]

    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Sounds that help you sleep",
            body: "Mix rain, noise and low tones, set a timer, and let the room go quiet on its own.",
            kind: .welcome
        ),
        OnboardingStep(
            id: "goal",
            title: "What do you want help with?",
            body: "Your first mix is shaped around it.",
            kind: .question(OnboardingQuestion(id: "goal", options: [
                OnboardingOption(id: "fall-asleep", label: "Falling asleep", detail: "My mind keeps going at bedtime"),
                OnboardingOption(id: "stay-asleep", label: "Staying asleep", detail: "I wake up during the night"),
                OnboardingOption(id: "block-noise", label: "Blocking out noise", detail: "Traffic, neighbours, a snorer"),
                OnboardingOption(id: "wind-down", label: "Winding down", detail: "Reading, resting, a quieter evening"),
            ]))
        ),
        OnboardingStep(
            id: "sounds",
            title: "Which sounds relax you most?",
            body: "Pick one to start with. You can mix all of them later.",
            kind: .question(OnboardingQuestion(id: "sounds", options: [
                OnboardingOption(id: "rain", label: "Rain", detail: "Steady rain with distant thunder rumble"),
                OnboardingOption(id: "steady", label: "Steady noise", detail: "Pink noise and a fan, like a quiet room"),
                OnboardingOption(id: "deep", label: "Deep and low", detail: "Brown noise with a soft drone"),
                OnboardingOption(id: "nature", label: "Wind and waves", detail: "Slow swells and moving air"),
            ]))
        ),
        OnboardingStep(
            id: "fall-asleep-time",
            title: "How long does it take you to fall asleep?",
            body: "This sets how long the mix plays before it fades out.",
            kind: .question(OnboardingQuestion(id: "fallAsleepTime", options: [
                OnboardingOption(id: "quick", label: "Under 15 minutes"),
                OnboardingOption(id: "half-hour", label: "About half an hour"),
                OnboardingOption(id: "hour", label: "Close to an hour"),
                OnboardingOption(id: "longer", label: "Longer than that"),
            ]))
        ),
        OnboardingStep(
            id: "plan",
            title: "Your night",
            body: "Built from your answers. Change it any time.",
            kind: .plan
        ),
    ]
}
