import SwiftUI

/// A rounded rose-tinted card with an icon, a label and a check. The chosen card gets a rose edge.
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
                            .font(.title3)
                    }
                }
                .frame(width: 28)
                .accessibilityHidden(true)
                Text(option.title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                CheckCircle(isOn: isSelected)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 58)
            .background(Theme.accent.opacity(isSelected ? 0.1 : 0.05), in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                    .strokeBorder(Theme.accent, lineWidth: isSelected ? Theme.Stroke.selected : 0)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
