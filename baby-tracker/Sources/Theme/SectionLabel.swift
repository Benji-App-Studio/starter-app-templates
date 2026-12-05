import SwiftUI

/// A small heading above a group of rows.
struct SectionLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}
