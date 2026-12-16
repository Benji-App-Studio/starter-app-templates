import SwiftUI

/// A settings row: a light ink line icon in a fixed column, then the title, like a page in a
/// paper planner. Keeps every row's text on one left edge whatever the symbol's width.
struct RowLabelStyle: LabelStyle {
    @ScaledMetric(relativeTo: .body) private var iconWidth: CGFloat = 28

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            configuration.icon
                .font(.body.weight(.light))
                .foregroundStyle(Theme.ink)
                .frame(width: iconWidth)
                .accessibilityHidden(true)
            configuration.title
                .foregroundStyle(Theme.ink)
        }
        .padding(.vertical, 3)
    }
}

extension LabelStyle where Self == RowLabelStyle {
    static var row: RowLabelStyle { RowLabelStyle() }
}
