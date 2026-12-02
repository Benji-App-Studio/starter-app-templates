import SwiftUI

/// Today, Yesterday, or the day an edited expense already had.
struct DayChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(isSelected ? Theme.raised : Theme.ink)
                .lineLimit(1)
                .padding(.horizontal, Theme.Spacing.sm)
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
