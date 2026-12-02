import SwiftUI

/// A group of settings straight on the page: a rounded title, then its rows split by hairlines that
/// start at the text column, like the day's log. No card around it; the page stays airy.
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        row
                        if row.id != rows.last?.id {
                            Rectangle()
                                .fill(Theme.hairline)
                                .frame(height: Theme.Stroke.hairline)
                                .padding(.leading, Theme.Size.symbolColumn + Theme.Spacing.sm)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
        }
    }
}
