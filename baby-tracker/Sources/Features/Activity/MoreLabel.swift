import SwiftUI

/// The last row of a card, leading to the rest.
struct MoreLabel: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(Theme.Typeface.callout.weight(.medium))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .accessibilityHidden(true)
        }
        .foregroundStyle(Theme.accent)
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
    }
}
