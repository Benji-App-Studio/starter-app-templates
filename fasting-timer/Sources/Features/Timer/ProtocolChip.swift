import SwiftUI

/// One plan: the ratio, the name under it. The selected chip takes a dawn tint.
struct ProtocolChip: View {
    let plan: FastingProtocol
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(plan.id)
                    .font(Theme.Typeface.ratio)
                    .monospacedDigit()
                    .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                Text(plan.name)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(1)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.chipHeight)
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .glassEffect(
                .regular.tint(isSelected ? Theme.accent.opacity(Theme.Tint.selected) : nil).interactive(),
                in: .rect(cornerRadius: Theme.Radius.row)
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel("\(plan.id), \(plan.name)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
