import SwiftUI

/// A single value being set on the ruler, with ✕ and ✓ in place of the tool bar.
enum EditorFocus: Equatable {
    case strength
    case adjust(AdjustKind)
    case lightAmount

    var title: String {
        switch self {
        case .strength: "Strength"
        case .adjust(let kind): kind.title
        case .lightAmount: "Amount"
        }
    }

    var range: ClosedRange<Double> {
        switch self {
        case .strength, .lightAmount: 0...1
        case .adjust(let kind): kind.range
        }
    }

    /// Where Reset puts the value: full strength, the recipe's default light amount, or zero.
    var resetValue: Double {
        switch self {
        case .strength: 1
        case .lightAmount: EditRecipe.original.lightAmount
        case .adjust: 0
        }
    }

    var keyPath: WritableKeyPath<EditRecipe, Double> {
        switch self {
        case .strength: return \EditRecipe.intensity
        case .lightAmount: return \EditRecipe.lightAmount
        case .adjust(let kind):
            let adjust: WritableKeyPath<EditRecipe, Adjustments> = \.adjust
            return adjust.appending(path: kind.keyPath)
        }
    }
}
