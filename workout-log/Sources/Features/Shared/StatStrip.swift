import SwiftUI

/// Scoreboard cells side by side on one table, split by hairlines. At accessibility text sizes the
/// cells stack instead, so the numbers keep their size rather than shrinking to fit a row.
struct StatStrip<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let stacked = dynamicTypeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        TablePanel {
            layout {
                Group(subviews: content) { cells in
                    ForEach(cells.indices, id: \.self) { index in
                        if index > 0 {
                            Rectangle()
                                .fill(Theme.hairline)
                                .frame(width: stacked ? nil : Theme.Line.hairline, height: stacked ? Theme.Line.hairline : nil)
                                .accessibilityHidden(true)
                        }
                        cells[index]
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
