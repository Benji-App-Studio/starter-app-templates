import Foundation

/// One row of the paywall's label: what you get on the left, its value in the right column.
struct Benefit: Identifiable {
    var id: String { text }
    let text: String
    /// `{target}` is replaced with the daily calorie target.
    let value: String
    /// Shows the three macro color keys instead of the value text.
    var showsMacroKeys = false
}
