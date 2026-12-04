import Foundation

/// The currencies the pack-cost step offers.
nonisolated enum Currency {
    static let codes = ["USD", "EUR", "GBP", "CAD", "AUD", "INR", "JPY", "CHF", "SEK", "BRL"]

    static func symbol(for code: String) -> String {
        let locale = Locale.availableIdentifiers.lazy
            .map(Locale.init(identifier:))
            .first { $0.currency?.identifier == code }
        return locale?.currencySymbol ?? code
    }

    static func format(_ amount: Double, code: String, fractions: Bool = false) -> String {
        amount.formatted(.currency(code: code).precision(.fractionLength(fractions ? 2 : 0)))
    }
}
