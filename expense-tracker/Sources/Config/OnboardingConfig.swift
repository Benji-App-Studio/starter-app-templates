import Foundation

/// The onboarding in order: welcome, three questions, two feature pages, social proof. Answers are
/// stored in `AppModel.answers` under each question id. Edit copy and options here.
enum OnboardingConfig {
    static let source = OnboardingQuestion(
        id: "source",
        title: "How did you hear about \(AppConfig.name)?",
        options: [
            OnboardingOption(icon: "bag", title: "App Store", isSymbol: true),
            OnboardingOption(icon: "camera", title: "Instagram", isSymbol: true),
            OnboardingOption(icon: "music.note", title: "TikTok", isSymbol: true),
            OnboardingOption(icon: "person.2", title: "Facebook", isSymbol: true),
            OnboardingOption(icon: "heart", title: "Friends / Family", isSymbol: true),
            OnboardingOption(icon: "ellipsis", title: "Others", isSymbol: true),
        ],
        allowsMultiple: false
    )

    static let saveFor = OnboardingQuestion(
        id: "saveFor",
        title: "What would you like to save for?",
        options: [
            OnboardingOption(icon: "🚨", title: "Emergency fund"),
            OnboardingOption(icon: "✈️", title: "Vacation"),
            OnboardingOption(icon: "🚗", title: "New car"),
            OnboardingOption(icon: "🏡", title: "New home"),
            OnboardingOption(icon: "💍", title: "Wedding"),
            OnboardingOption(icon: "🌴", title: "Retirement"),
            OnboardingOption(icon: "🎯", title: "Others"),
        ],
        allowsMultiple: true
    )

    static let goal = OnboardingQuestion(
        id: "goal",
        title: "What's your main financial goal?",
        options: [
            OnboardingOption(icon: "🛍️", title: "Save for a big purchase"),
            OnboardingOption(icon: "💳", title: "Pay off debts"),
            OnboardingOption(icon: "🆘", title: "Build an emergency fund"),
            OnboardingOption(icon: "📈", title: "Invest for the future"),
            OnboardingOption(icon: "📊", title: "General budgeting"),
            OnboardingOption(icon: "💰", title: "Build savings"),
        ],
        allowsMultiple: true
    )

    static let steps: [OnboardingStep] = [
        .welcome, .question(source), .question(saveFor), .question(goal), .budgetTour, .goalsTour, .reviews,
    ]

    /// Rows on the budget feature page: category, amount, colour index.
    static let tourBudget: [(String, Double, Int)] = [
        ("Rent", 400, 0), ("Groceries", 250, 1), ("Travel", 150, 5), ("Restaurant", 80, 6),
        ("Fuel", 70, 2), ("Gym", 50, 3), ("Coffee", 30, 7),
    ]

    /// The first "save for" pick becomes a savings account with this goal on the Accounts tab.
    /// Picks not listed here (Others) make no account.
    static let goalAccounts: [String: (type: AccountType, goal: Double)] = [
        "Emergency fund": (.emergencyFund, 5_000),
        "Vacation": (.savings, 3_000),
        "New car": (.savings, 15_000),
        "New home": (.savings, 30_000),
        "Wedding": (.savings, 20_000),
        "Retirement": (.investment, 50_000),
    ]
}
