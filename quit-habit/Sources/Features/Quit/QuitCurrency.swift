import Foundation

/// The currencies the Settings picker offers. Add codes here to offer more.
nonisolated enum QuitCurrency: String, CaseIterable, Codable, Identifiable {
    case usd = "USD", eur = "EUR", gbp = "GBP", cad = "CAD", aud = "AUD", inr = "INR"

    var id: String { rawValue }

    func format(_ amount: Double, fractionDigits: Int = 2) -> String {
        amount.formatted(.currency(code: rawValue).precision(.fractionLength(fractionDigits)))
    }
}
