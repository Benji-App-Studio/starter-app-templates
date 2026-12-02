import Foundation

/// A quiet second action under the amount sheet's button, e.g. "Use recommended (2,300 ml)".
struct AmountSheetAction {
    let title: String
    let action: () -> Void
}
