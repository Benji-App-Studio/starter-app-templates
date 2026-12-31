import SwiftUI

/// A serif heading on the page with its card of rows under it.
struct ListSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, Theme.Spacing.xxs)
            FormGroup { content }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
