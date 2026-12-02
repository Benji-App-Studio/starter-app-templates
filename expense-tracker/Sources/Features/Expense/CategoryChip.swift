import SwiftUI

/// One category on the strip. The chosen one is set in ink, like a word circled on the page.
struct CategoryChip: View {
    let category: SpendingCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(category.label, systemImage: category.symbol)
                .font(Theme.Typeface.callout)
                .foregroundStyle(isSelected ? Theme.raised : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.hit)
                .background(isSelected ? Theme.ink : .clear, in: .capsule)
                .overlay {
                    Capsule().strokeBorder(isSelected ? .clear : Theme.rule, lineWidth: Theme.Stroke.rule)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
