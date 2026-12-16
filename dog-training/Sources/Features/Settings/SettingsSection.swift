import SwiftUI

/// A group of Settings cards under a small uppercase label, with an optional note below.
struct SettingsSection<Content: View, Footer: View>: View {
    let title: String
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title.uppercased())
                .font(Theme.Typeface.small.weight(.semibold))
                .tracking(1)
                .foregroundStyle(Theme.muted)
                .padding(.leading, Theme.Spacing.xs)
                .accessibilityAddTraits(.isHeader)
            content
            footer
        }
    }
}

extension SettingsSection where Footer == EmptyView {
    init(title: String, @ViewBuilder content: () -> Content) {
        self.init(title: title, content: content) { EmptyView() }
    }
}
