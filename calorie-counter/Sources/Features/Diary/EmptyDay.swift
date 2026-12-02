import SwiftUI

/// A day with nothing logged: the drawn plate and one sentence. The pinned button is the action.
struct EmptyDay: View {
    let title: String
    let message: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            PlateDrawing(size: Theme.Size.plateInline)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}
