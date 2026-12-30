import SwiftUI

/// A column whose rows are carried by the wind one after the other.
struct GustStack<Content: View>: View {
    var alignment = HorizontalAlignment.leading
    var spacing = Theme.Spacing.xl
    /// The order of the first row; a title above the column takes 0.
    var from = 1
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: alignment, spacing: spacing) {
            Group(subviews: content) { rows in
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    row.gust(from + index)
                }
            }
        }
    }
}
