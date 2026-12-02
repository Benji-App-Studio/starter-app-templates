import SwiftUI

/// A named group of Settings rows on the sky, with an optional note under the last row.
struct SettingsSection<Content: View, Footer: View>: View {
    let title: String
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(title: title)
                .padding(.bottom, Theme.Spacing.xs)
            content
            footer
                .padding(.top, Theme.Spacing.xs)
        }
    }
}

extension SettingsSection where Footer == EmptyView {
    init(title: String, @ViewBuilder content: () -> Content) {
        self.init(title: title, content: content, footer: { EmptyView() })
    }
}
