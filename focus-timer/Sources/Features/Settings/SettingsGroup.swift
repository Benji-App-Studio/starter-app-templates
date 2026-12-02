import SwiftUI

/// A titled group of Settings rows printed on the paper, a hairline between rows, no card: the same
/// cardless page as History. An optional note sits under the last row.
struct SettingsGroup<Content: View, Note: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @ViewBuilder let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        if row.id != rows.first?.id {
                            Rule()
                        }
                        row
                    }
                }
            }
            note
        }
    }
}

extension SettingsGroup where Note == EmptyView {
    init(title: String, @ViewBuilder content: () -> Content) {
        self.init(title: title, content: content, note: { EmptyView() })
    }
}
