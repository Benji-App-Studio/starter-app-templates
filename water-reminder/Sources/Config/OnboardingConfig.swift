import Foundation

/// The onboarding flow: welcome, three questions, then the plan. The three answers (weight,
/// activity, climate) set the daily goal in `GoalMath`; keep the question ids and option ids in step
/// with the keys there.
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Welcome to \(AppConfig.name)",
            body: "Three quick questions and we will work out how much water you need each day."
        ),
        OnboardingStep(
            id: "weight",
            title: "How much do you weigh?",
            body: "Body weight is the biggest factor in how much water you need.",
            question: OnboardingQuestion(id: "weight", options: [
                OnboardingOption(id: "under-55", label: "Under 55 kg", detail: "Under 120 lb"),
                OnboardingOption(id: "55-70", label: "55–70 kg", detail: "120–155 lb"),
                OnboardingOption(id: "70-85", label: "70–85 kg", detail: "155–185 lb"),
                OnboardingOption(id: "85-100", label: "85–100 kg", detail: "185–220 lb"),
                OnboardingOption(id: "over-100", label: "Over 100 kg", detail: "Over 220 lb"),
            ])
        ),
        OnboardingStep(
            id: "activity",
            title: "How active are you?",
            body: "Sweat has to be replaced. Pick a typical day.",
            question: OnboardingQuestion(id: "activity", options: [
                OnboardingOption(id: "sitting", label: "Mostly sitting"),
                OnboardingOption(id: "light", label: "On my feet a few hours"),
                OnboardingOption(id: "active", label: "I exercise most days"),
                OnboardingOption(id: "intense", label: "Hard training or physical work"),
            ])
        ),
        OnboardingStep(
            id: "climate",
            title: "What is the weather like where you live?",
            body: "Warm weather means you lose more water without noticing.",
            question: OnboardingQuestion(id: "climate", options: [
                OnboardingOption(id: "cool", label: "Cool or mild"),
                OnboardingOption(id: "warm", label: "Warm"),
                OnboardingOption(id: "hot", label: "Hot or humid"),
            ])
        ),
        OnboardingStep(
            id: "plan",
            title: "Your daily goal is ready",
            body: "Log every glass with one tap and let the reminders keep you on track until the goal is full.",
            isPlan: true
        ),
    ]

    /// While the plan is being worked out.
    static let buildingTitle = "Working out your goal"
    static let buildingBody = "From your weight, your activity and your weather."

    /// What the welcome step says the app does, one plain line each.
    static let welcomeLines: [Benefit] = [
        Benefit(symbol: "scalemass", text: "A daily goal from three answers"),
        Benefit(symbol: "drop", text: "One tap for every cup, from any screen"),
        Benefit(symbol: "bell", text: "Reminders between times you choose"),
    ]
}
