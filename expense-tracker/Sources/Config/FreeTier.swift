import Foundation

/// What works without the purchase. Everything else opens the paywall.
enum FreeTier {
    /// Accounts a free user can keep, including Default.
    static let accountLimit = 2
    static let repeatingTransactions = false
    static let csvExport = false
}
