import SwiftUI

/// System, light and dark as three swatches, the chosen one with its name in a capsule.
struct AppearancePicker: View {
    @Binding var selection: Appearance

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(Appearance.allCases) { option in
                Button {
                    selection = option
                } label: {
                    VStack(spacing: Theme.Spacing.xs) {
                        swatch(option)
                            .frame(width: Theme.Size.appearanceSwatch, height: Theme.Size.appearanceSwatch)
                            .overlay { Circle().strokeBorder(Theme.hairline, lineWidth: 1) }
                            .overlay {
                                Circle()
                                    .strokeBorder(Theme.accent, lineWidth: selection == option ? 3 : 0)
                                    .padding(-5)
                            }
                        Text(option.title)
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(selection == option ? Theme.onAccent : Theme.secondary)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(selection == option ? Theme.accent : .clear, in: .capsule)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(option.title)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }

    @ViewBuilder private func swatch(_ option: Appearance) -> some View {
        switch option {
        case .system:
            Circle()
                .fill(Theme.Swatch.paper)
                .overlay {
                    Circle().trim(from: 0.25, to: 0.75).fill(Theme.Swatch.ink).rotationEffect(.degrees(-90))
                }
        case .light:
            Circle().fill(Theme.Swatch.paper)
        case .dark:
            Circle().fill(Theme.Swatch.ink)
        }
    }
}
