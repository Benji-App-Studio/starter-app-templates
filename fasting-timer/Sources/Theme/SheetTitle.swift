import SwiftUI

/// The top of the History and Settings sheets: the name in Sora Light at display size and one
/// line under it that says where things stand. It scrolls with the content; the glass toolbar
/// buttons stay above it.
struct SheetTitle: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(Theme.Typeface.callout)
                .monospacedDigit()
                .foregroundStyle(Theme.muted)
                .contentTransition(.opacity)
        }
        .lineLimit(2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
