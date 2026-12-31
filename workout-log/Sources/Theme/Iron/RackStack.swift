import SwiftUI

/// A column whose rows slide on one after the other when the page turns.
struct RackStack<Content: View>: View {
    var alignment = HorizontalAlignment.leading
    var spacing = Theme.Spacing.md
    /// The order of the first row; what stands above the column takes 0.
    var from = 1
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: alignment, spacing: spacing) {
            Group(subviews: content) { rows in
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    row.racked(from + index)
                }
            }
        }
    }
}
