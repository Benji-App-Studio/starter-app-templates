import SwiftUI

/// A section title on the tab pages, with an optional trailing action.
struct SectionHeader: View {
    let title: String
    var action: (title: String, run: () -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let action {
                TextLink(title: action.title, alignment: .trailing, action: action.run)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}
