import SwiftUI

/// One of the two trial choices: a bold line, a quieter line under it, and a radio on the right.
struct TrialOptionCard: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(subtitle)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                }
                Spacer(minLength: Theme.Spacing.sm)
                Circle()
                    .strokeBorder(isSelected ? Theme.accent : Theme.muted.opacity(0.6), lineWidth: 2.5)
                    .background {
                        Circle()
                            .fill(Theme.accent)
                            .scaleEffect(isSelected ? 1 : 0.01)
                            .opacity(isSelected ? 1 : 0)
                    }
                    .frame(width: 38, height: 38)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.muted.opacity(0.45), lineWidth: isSelected ? 3 : 1.5)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}
