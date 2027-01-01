import Foundation

/// What a person wanted when the price page opened. The page names it, so the reason is never a guess.
enum PremiumFeature: String, Identifiable, CaseIterable {
    case everything, accounts, repeating, csv

    var id: String { rawValue }

    /// The title of the price page.
    var title: String {
        switch self {
        case .everything: "Open the rest of \(AppConfig.name)"
        case .accounts: "Add another account"
        case .repeating: "Let it write itself"
        case .csv: "Take your entries with you"
        }
    }

    /// The line under the title.
    var message: String {
        switch self {
        case .everything: "Envelopes and entries are free, as many as you like. Premium adds three things."
        case .accounts: "The free app holds \(FreeTier.accountLimit) accounts. Premium has no limit."
        case .repeating: "Rent, pay, a subscription: set it once and it is written on its day."
        case .csv: "One file with every entry, for a spreadsheet."
        }
    }
}
