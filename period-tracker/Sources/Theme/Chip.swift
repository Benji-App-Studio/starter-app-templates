import SwiftUI

/// A selectable capsule: moods, sex life, flow and filters. Selected turns solid pink with white
/// text; unselected sits on the well colour. Tapping again deselects (the caller decides).
struct Chip: View {
    let title: String
    var symbol: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if let symbol {
                    Image(systemName: symbol)
                }
                Text(title)
            }
            .font(Theme.Typeface.callout.weight(.medium))
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(isSelected ? Theme.accent : Theme.well, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
