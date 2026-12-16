import SwiftUI

/// A soft rose card with an icon, a label and a ring on the right. The chosen card gains a rose edge
/// and its ring fills with a check.
struct OptionCard: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Group {
                    if option.isSymbol {
                        Image(systemName: option.icon)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Theme.accent)
                    } else {
                        Text(option.icon)
                            .font(.title2)
                    }
                }
                .frame(width: 32)
                .accessibilityHidden(true)
                Text(option.title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                CheckCircle(isOn: isSelected, faintWhenOff: true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.option)
            .background(Theme.accent.opacity(isSelected ? 0.1 : 0.06), in: .rect(cornerRadius: Theme.Radius.option, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.option, style: .continuous)
                    .strokeBorder(Theme.accent, lineWidth: isSelected ? Theme.Stroke.selected + 0.5 : 0)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
