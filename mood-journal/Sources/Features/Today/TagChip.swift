import SwiftUI

/// One tag. Picked tags take the colour of the day's mood, so the page reads as one wash.
struct TagChip: View {
    let tag: TagOption
    let isSelected: Bool
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            TagChipLabel(label: tag.label, symbol: tag.symbol, tint: isSelected ? tint : nil)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(tag.label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
