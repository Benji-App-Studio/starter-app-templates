import Foundation

/// The soft paywall: shown once after onboarding with a close button, and again from any Pro lock.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let benefits: [Benefit] = [
        Benefit(id: .starters, symbol: "books.vertical.fill", title: "Every starter deck in the library"),
        Benefit(id: .decks, symbol: "square.stack.3d.up.fill", title: "As many decks as you like"),
        Benefit(id: .folders, symbol: "folder.fill", title: "As many folders as you like"),
        Benefit(id: .speeds, symbol: "dial.medium.fill", title: "Speeds for languages and for medicine"),
        Benefit(id: .looks, symbol: "paintpalette.fill", title: "All card styles and fonts"),
        Benefit(id: .autoplay, symbol: "speaker.wave.2.fill", title: "Cards that read themselves out loud"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 4.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 3),
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime", period: "", mockPrice: 74.99),
    ]
    static let defaultPlan: PlanID = .yearly
    /// The boxes in the picture at the top.
    static let coverIDs = ["german", "states", "cell", "math", "space"]

    /// The title answers what the person just tapped.
    static func headline(for reason: ProRequest.Reason) -> String {
        switch reason {
        case .overview: "More boxes, more ways to learn"
        case .decks: "Your \(ProLimits.freeDecks) free decks are full"
        case .folders: "Your \(ProLimits.freeFolders) free folders are full"
        case .deck(let deck): "Unlock \(deck.title)"
        case .algorithm: "Choose your learning speed"
        case .cardLook: "Give your cards their own look"
        case .autoplay: "Let the cards do the talking"
        }
    }

    static func benefits(for reason: ProRequest.Reason) -> [Benefit] {
        let asked: Benefit.ID? = switch reason {
        case .overview: nil
        case .decks: .decks
        case .folders: .folders
        case .deck: .starters
        case .algorithm: .speeds
        case .cardLook: .looks
        case .autoplay: .autoplay
        }
        return benefits.filter { $0.id == asked } + benefits.filter { $0.id != asked }
    }
}
