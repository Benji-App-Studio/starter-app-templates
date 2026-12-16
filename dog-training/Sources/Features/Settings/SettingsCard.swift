import SwiftUI

/// The white card each Settings row sits on, at least 72 pt tall.
struct SettingsCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.settingsRow, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
    }
}

extension View {
    func settingsCard() -> some View {
        modifier(SettingsCard())
    }
}
