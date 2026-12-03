import Foundation

enum ChoiceLayout {
    /// Full-width cards, one per row; tapping advances.
    case list
    /// Full-width cards with checkboxes and a Next button.
    case multi
    /// Two half-width cards side by side; tapping advances.
    case yesNo
    /// A horizontal row of capsules; tapping advances.
    case pills
}
