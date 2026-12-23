import SwiftUI

/// A full-width capsule option: soft violet with an empty ring when off, solid pink with a white
/// check when on.
struct SelectRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                CheckMark(isOn: isSelected, inverted: isSelected)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accent : Theme.violetSoft, in: .rect(cornerRadius: Theme.Size.optionHeight / 2))
            .contentShape(.rect(cornerRadius: Theme.Size.optionHeight / 2))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
