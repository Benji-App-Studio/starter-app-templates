import SwiftUI

/// A section heading on Home, with an optional "See All" on the right.
struct SectionTitle: View {
    let title: String
    var onSeeAll: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let onSeeAll {
                TextButton(title: "See All", action: onSeeAll)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
