import Foundation

/// Everything the paywall says and sells. The paywall is soft: it has a close button, and closing
/// it once shows the one-time offer.
nonisolated enum PaywallConfig {
    /// Books a free account can hold. PRO lifts the limit.
    static let freeBookLimit = 10

    static let headline = "Finish your reading list with PRO"

    static let slides: [PaywallSlide] = [
        PaywallSlide(symbol: "books.vertical.fill", title: "Unlimited books",
                     text: "Add as many books as you want. The \(freeBookLimit)-book limit is lifted."),
        PaywallSlide(symbol: "chart.line.uptrend.xyaxis", title: "All-time statistics",
                     text: "See your reading by month, by year and since your first page."),
        PaywallSlide(symbol: "doc.richtext.fill", title: "Book summary",
                     text: "Turn a book's quotes, thoughts and words into a PDF you can print or share."),
        PaywallSlide(symbol: "paintpalette.fill", title: "Every look",
                     text: "Unlock all colour looks without spending leaves."),
        PaywallSlide(symbol: "list.bullet.rectangle.portrait.fill", title: "Session details",
                     text: "Pace, minutes per page and pages per hour for every reading session."),
        PaywallSlide(symbol: "square.stack.3d.up.fill", title: "Unlimited shelves",
                     text: "Make as many of your own shelves as you like."),
    ]

    /// Neutral facts about the app, shown where the reference shows awards. All of them are true
    /// of this template as shipped; change them only to other facts.
    static let badges: [(symbol: String, text: String)] = [
        (symbol: "wifi.slash", text: "Works offline"),
        (symbol: "lock.fill", text: "Stays on your phone"),
    ]
    static let proofLine = "No account. No ads. Just your books."

    /// What PRO changes, said by the mascot instead of invented customer quotes.
    static let notes: [String] = [
        "Tracking every session makes it easier to see a book through to the last page.",
        "A month of reading looks very different on a chart than it feels day to day.",
        "Your quotes are worth keeping. A summary keeps them in one place.",
    ]

    static let comparison: [ComparisonRow] = [
        ComparisonRow(title: "Session timer and goals", isFree: true),
        ComparisonRow(title: "Quotes, thoughts and words", isFree: true),
        ComparisonRow(title: "Unlimited books", isFree: false),
        ComparisonRow(title: "All-time statistics", isFree: false),
        ComparisonRow(title: "Session details", isFree: false),
        ComparisonRow(title: "Book summary PDF", isFree: false),
        ComparisonRow(title: "Every colour look", isFree: false),
    ]

    static let plans: [PlanConfig] = [
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "1 month", months: 1, mockPrice: 9.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "12 months", months: 12, mockPrice: 29.99),
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "lifetime", months: nil, mockPrice: 149.99),
    ]
    static let defaultPlan: PlanID = .yearly

    /// The one-time offer: the yearly plan at a lower price, as its own package.
    static let offer = PlanConfig(id: .offer, packageID: "offer_annual", title: "Yearly", months: 12, mockPrice: 14.99)
    static let offerTitle = "Your one-time offer"
    static let offerWarning = "Once you close your one-time offer, it's gone!"

    static let footnote = "Cancel anytime."
}
