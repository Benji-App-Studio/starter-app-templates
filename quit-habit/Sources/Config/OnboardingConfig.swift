import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    var hint: String?
    var symbol: String?
}

struct OnboardingQuestion: Hashable {
    /// Key the answer is stored under in `AppModel.answers`.
    let id: String
    let options: [OnboardingOption]
}

struct OnboardingStep: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    /// Single-choice question. The button stays disabled until an option is picked.
    var question: OnboardingQuestion?
}

/// The onboarding flow. The answers feed the counter: `habit` picks the preset (unit names,
/// "Smoke-free"), `amount` sets units per day, `spend` sets money per day. Keep those three question
/// ids; the last step shows the first month computed from them and finishes onboarding.
enum OnboardingConfig {
    /// The closing step that builds the plan before the paywall.
    static let planStepID = "plan"

    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Make this the last time",
            body: "\(AppConfig.name) keeps count of the time, the money and the habit you leave behind, and stays with you when a craving hits."
        ),
        OnboardingStep(
            id: "habit",
            title: "What are you leaving behind?",
            body: "This sets what the counter counts.",
            question: OnboardingQuestion(id: "habit", options: [
                OnboardingOption(id: HabitID.smoking.rawValue, label: "Smoking", hint: "Cigarettes, counted one by one", symbol: HabitID.smoking.habit.symbol),
                OnboardingOption(id: HabitID.vaping.rawValue, label: "Vaping", hint: "Counted in puffs", symbol: HabitID.vaping.habit.symbol),
                OnboardingOption(id: HabitID.drinking.rawValue, label: "Drinking", hint: "Counted in drinks", symbol: HabitID.drinking.habit.symbol),
                OnboardingOption(id: HabitID.other.rawValue, label: "Something else", hint: "Counted each time you would have", symbol: HabitID.other.habit.symbol),
            ])
        ),
        OnboardingStep(
            id: "amount",
            title: "How much, on a typical day?",
            body: "Roughly is fine. Fine-tune it later in Settings.",
            question: OnboardingQuestion(id: "amount", options: [
                OnboardingOption(id: AmountID.light.rawValue, label: "A little", hint: "Now and then"),
                OnboardingOption(id: AmountID.moderate.rawValue, label: "A fair amount", hint: "Most days, several times"),
                OnboardingOption(id: AmountID.heavy.rawValue, label: "A lot", hint: "Every day, through the day"),
                OnboardingOption(id: AmountID.constant.rawValue, label: "All day", hint: "It ran the day"),
            ])
        ),
        OnboardingStep(
            id: "spend",
            title: "What did it cost you per day?",
            body: "Every hour you stay free turns into money kept.",
            question: OnboardingQuestion(id: "spend", options: [
                OnboardingOption(id: SpendID.under5.rawValue, label: "Under $5"),
                OnboardingOption(id: SpendID.fiveTo10.rawValue, label: "$5 to $10"),
                OnboardingOption(id: SpendID.tenTo20.rawValue, label: "$10 to $20"),
                OnboardingOption(id: SpendID.over20.rawValue, label: "More than $20"),
            ])
        ),
        OnboardingStep(
            id: planStepID,
            title: "Your counter is set",
            body: "Your first month, if you start today."
        ),
    ]
}
