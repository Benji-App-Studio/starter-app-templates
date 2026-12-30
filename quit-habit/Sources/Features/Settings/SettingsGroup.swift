import SwiftUI

/// A heading and its rows on one card, divided by hairlines.
struct SettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            SettingsHeading(title: title)
            VStack(spacing: 0) {
                content
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(Theme.surface.raised, in: .rect(cornerRadius: Theme.Radius.card))
        }
    }
}
