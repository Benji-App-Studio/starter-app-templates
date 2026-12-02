import Foundation

/// The onboarding flow: welcome, three questions, and the plan built from the answers.
/// The answers feed the app: `budget` sets the monthly total, `topCategory` takes the biggest share
/// and is the default when logging, `payday` is the day the month resets. Option ids map to amounts
/// and days in `Features/Ledger/BudgetPlan.swift`; change both files together.
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "One number a day",
            body: "\(AppConfig.name) turns your monthly budget into what you can spend today, and keeps it honest with every expense you log. No bank login. Nothing leaves your phone."
        ),
        OnboardingStep(
            id: "budget",
            title: "How much do you want to spend a month?",
            body: "Everything except rent and savings.",
            question: OnboardingQuestion(id: "budget", ledgerLabel: "Monthly budget", options: [
                OnboardingOption(id: "under-1000", label: "Under $1,000"),
                OnboardingOption(id: "1000-2000", label: "$1,000 to $2,000"),
                OnboardingOption(id: "2000-3500", label: "$2,000 to $3,500"),
                OnboardingOption(id: "over-3500", label: "Over $3,500"),
            ])
        ),
        OnboardingStep(
            id: "topCategory",
            title: "Where does most of it go?",
            body: "That category gets the biggest share and comes up first when you log.",
            question: OnboardingQuestion(id: "topCategory", ledgerLabel: "Most of it goes to", options: [
                OnboardingOption(id: "food", label: "Food & drink"),
                OnboardingOption(id: "shopping", label: "Shopping"),
                OnboardingOption(id: "bills", label: "Bills"),
                OnboardingOption(id: "fun", label: "Going out"),
            ])
        ),
        OnboardingStep(
            id: "payday",
            title: "When does your money month start?",
            body: "Your budget resets on this day, so the daily number lines up with your pay.",
            question: OnboardingQuestion(id: "payday", ledgerLabel: "Month starts on", options: [
                OnboardingOption(id: "first", label: "The 1st"),
                OnboardingOption(id: "fifteenth", label: "The 15th"),
                OnboardingOption(id: "twenty-fifth", label: "The 25th"),
                OnboardingOption(id: "unsure", label: "Not sure, use the 1st"),
            ])
        ),
        OnboardingStep(
            id: "plan",
            title: "Your plan",
            body: "Built from your answers. Change any of it later in Budgets and Settings.",
            isPlan: true
        ),
    ]
}
