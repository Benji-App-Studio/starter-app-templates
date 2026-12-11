import Foundation

/// The special offer shown when the paywall is closed, and as a badge on the Plan tab while it runs.
enum OfferConfig {
    static let title = "Limited Time Offer!"
    static let percentOff = 60
    /// How long the countdown runs once the offer first appears.
    static let duration: TimeInterval = 15 * 60
    static let pitch = "Access to your personal Kegel plan"
    static let planTitle = "Yearly Premium"
    static let footnote = "Billed yearly. Cancel anytime."

    /// The struck-through "before" price for the offer.
    /// The struck-through price: the offer price before the discount, ending in .99.
    static func regularPrice(for offerPrice: Decimal) -> Decimal {
        let raw = NSDecimalNumber(decimal: offerPrice / Decimal(100 - percentOff) * 100).doubleValue
        return Decimal(raw.rounded(.up)) - Decimal(1) / 100
    }
}
