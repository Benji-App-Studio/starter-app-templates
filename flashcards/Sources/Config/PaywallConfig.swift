import Foundation

/// The soft paywall: shown once after onboarding with a close button, and again from any Pro lock.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Premium"
    static let benefits: [Benefit] = [
        Benefit(symbol: "paintpalette", title: "Customize cards", detail: "Card styles, fonts and text sizes"),
        Benefit(symbol: "books.vertical", title: "All starter decks", detail: "Every deck in the library, including new ones"),
        Benefit(symbol: "infinity", title: "Learn without limits", detail: "As many decks, folders and cards as you like"),
        Benefit(symbol: "slider.horizontal.3", title: "Optimize spaced repetition", detail: "Language and medical algorithm presets"),
        Benefit(symbol: "speaker.wave.2", title: "Master pronunciation", detail: "Autoplay speech on every card"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 4.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Annual", period: "year", mockPrice: 29.99, trialDays: 3),
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime", period: "", mockPrice: 74.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime on the App Store. Payment is charged to your Apple ID."
}
