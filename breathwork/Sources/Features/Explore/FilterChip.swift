import SwiftUI

/// A category filter chip on Explore. Selected: coral fill; unselected: surface.
struct FilterChip: View {
    let title: String
    var symbol: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 40)
            .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
