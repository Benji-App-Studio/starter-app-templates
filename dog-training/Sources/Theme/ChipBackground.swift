import SwiftUI

/// The background of a `Chip` for each look.
struct ChipBackground: ViewModifier {
    let look: Chip.Look
    let isSelected: Bool

    func body(content: Content) -> some View {
        switch look {
        case .answer:
            content.selectableCapsule(isSelected: isSelected)
        case .filter:
            content
                .background(isSelected ? Theme.ink : Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(isSelected ? .clear : Theme.hairline, lineWidth: Theme.Stroke.hairline) }
                .animation(Motion.quick, value: isSelected)
        }
    }
}
