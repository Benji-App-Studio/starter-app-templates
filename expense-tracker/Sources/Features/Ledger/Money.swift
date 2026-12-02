import Foundation

/// Formatting for amounts kept in whole cents.
nonisolated enum Money {
    /// Currencies offered in Settings. Any ISO 4217 code works with `format`.
    static let currencies = ["USD", "EUR", "GBP", "INR", "CAD", "AUD"]

    /// "$1,250" for whole amounts, "$12.50" otherwise. Negative cents keep their sign.
    static func format(_ cents: Int, currency: String) -> String {
        let whole = cents % 100 == 0
        return (Decimal(cents) / 100).formatted(.currency(code: currency).precision(.fractionLength(whole ? 0 : 2)))
    }

    /// The currency's symbol on this device, e.g. "$" or "€".
    static func symbol(_ currency: String) -> String {
        let formatted = Decimal(0).formatted(.currency(code: currency).precision(.fractionLength(0)))
        let symbol = formatted.filter { !$0.isNumber && !$0.isWhitespace && $0 != "." && $0 != "," }
        return symbol.isEmpty ? currency : symbol
    }
}
