import SwiftUI

/// A line of text with a leading icon in a fixed-width column, so every row's text starts at the same x
/// whatever the symbol's own width. Used for paywall benefits and the trial checklist.
struct IconLine<Icon: View>: View {
    let text: String
    @ViewBuilder let icon: Icon
    @ScaledMetric(relativeTo: .body) private var column: CGFloat = 28

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            icon
                .frame(width: column)
                .accessibilityHidden(true)
            Text(text)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
