import SwiftUI

/// The gym-floor surface: rows on a table with an 8 pt corner and a hairline edge. Rows inside are
/// separated with `TableDivider`. No shadows.
struct TablePanel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.table))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.table)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
        }
    }
}
