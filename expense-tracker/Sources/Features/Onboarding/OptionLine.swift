import SwiftUI

/// One answer, written as a ruled line. Picking it ticks it in ledger green, like a checked entry.
struct OptionLine: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(option.label)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "checkmark")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .opacity(isSelected ? 1 : 0)
                    .frame(width: Theme.Size.leadingColumn)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(RowPressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
