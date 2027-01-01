import SwiftUI

/// One action in a settings card.
struct SettingsRow: View {
    let title: String
    let symbol: String
    var ink = Theme.ink
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .labelStyle(SettingsLabel(ink: ink))
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .contentShape(.rect)
        }
        .buttonStyle(.press)
    }
}

/// The symbol in the app's color, the words in one column.
struct SettingsLabel: LabelStyle {
    var ink = Theme.ink

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            configuration.icon.font(Theme.Typeface.strong).foregroundStyle(ink == Theme.ink ? Theme.accentInk : ink).frame(width: 28)
            configuration.title.font(Theme.Typeface.strong).foregroundStyle(ink).multilineTextAlignment(.leading)
        }
    }
}
