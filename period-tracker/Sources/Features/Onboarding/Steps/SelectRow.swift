import SwiftUI

/// A full-width option row: soft violet when off, solid pink with a white check when on.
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
                CheckMark(isOn: isSelected, inverted: true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accent : Theme.violetSoft, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
