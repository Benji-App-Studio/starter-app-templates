import SwiftUI

/// The shape every Settings row shares: at least 52 pt tall with a hairline above it, straight on
/// the sky with nothing raised (no grouped cards).
struct SettingsRowFrame: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.settingsRow, alignment: .leading)
            .overlay(alignment: .top) {
                Hairline()
            }
    }
}

extension View {
    /// Lays the view out as a Settings row.
    func settingsRow() -> some View {
        modifier(SettingsRowFrame())
    }
}
