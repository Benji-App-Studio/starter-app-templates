import SwiftUI

/// A group of Settings rows set into one key on the board, rows parted by hairlines, with an
/// optional title above it.
struct SettingsGroup<Content: View>: View {
    var title: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if let title {
                SettingsHeading(title: title)
            }
            VStack(spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        if row.id != rows.first?.id {
                            Rectangle()
                                .fill(Theme.hairline)
                                .frame(height: Theme.Line.hairline)
                                .padding(.leading, Theme.Spacing.md + Theme.Size.settingsSymbol + Theme.Spacing.sm)
                        }
                        row
                    }
                }
            }
            .key()
        }
    }
}
