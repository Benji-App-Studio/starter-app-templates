import SwiftUI

/// A section title on a page, at the page's margin.
struct PageHeading: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.title)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.gutter)
            .accessibilityAddTraits(.isHeader)
    }
}
