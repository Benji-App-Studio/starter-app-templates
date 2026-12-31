import SwiftUI

/// Rows that belong together on one rounded card, with a hairline between them that stops inside it.
struct RowCard<Content: View>: View {
    /// Where the hairline starts, past the symbols of the rows.
    var inset: CGFloat = 0
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(rows) { row in
                    VStack(spacing: 0) {
                        if row.id != rows.first?.id {
                            Divider().overlay(Theme.hairline).padding(.leading, inset)
                        }
                        row
                    }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
    }
}
