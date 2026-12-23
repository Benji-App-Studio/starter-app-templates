import SwiftUI

/// A small preview of the light or dark look (half and half for Automatic).
struct ThemeCard: View {
    let appearance: Appearance
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.sm) {
                preview
                    .frame(height: 96)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control - 4))
                Label(appearance.title, systemImage: appearance.symbol)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(isSelected ? Theme.accentInk : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.label)
            }
            .padding(Theme.Spacing.xs)
            .frame(maxWidth: .infinity)
            .selectionOutline(isSelected)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(appearance.title)
        .accessibilityAddTraits(.isButton)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder private var preview: some View {
        switch appearance {
        case .light: ThemeSwatch(scheme: .light)
        case .dark: ThemeSwatch(scheme: .dark)
        case .system:
            HStack(spacing: 0) {
                ThemeSwatch(scheme: .light)
                ThemeSwatch(scheme: .dark)
            }
        }
    }
}
