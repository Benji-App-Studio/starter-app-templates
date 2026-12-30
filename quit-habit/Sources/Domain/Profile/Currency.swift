import Foundation

/// The currencies the pack-cost step offers.
nonisolated enum Currency {
    static let codes = ["USD", "EUR", "GBP", "CAD", "AUD", "INR", "JPY", "CHF", "SEK", "BRL"]

    /// Fixed symbols for the offered codes: looking one up through the installed locales returned a
    /// different spelling ("$" or "US$") depending on which locale matched first.
    private static let symbols = [
        "USD": "$", "EUR": "€", "GBP": "£", "CAD": "CA$", "AUD": "A$",
        "INR": "₹", "JPY": "¥", "CHF": "CHF", "SEK": "kr", "BRL": "R$",
    ]

    /// The currency of the phone's region when the app offers it, dollars otherwise.
    static var local: String {
        guard let code = Locale.current.currency?.identifier, codes.contains(code) else { return "USD" }
        return code
    }

    static func symbol(for code: String) -> String {
        symbols[code] ?? code
    }

    static func format(_ amount: Double, code: String, fractions: Bool = false) -> String {
        amount.formatted(.currency(code: code).precision(.fractionLength(fractions ? 2 : 0)))
    }
}
