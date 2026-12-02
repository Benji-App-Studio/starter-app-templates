import SwiftUI

/// Scoreboard cells side by side on one table, split by hairlines.
struct StatStrip<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        TablePanel {
            HStack(spacing: 0) {
                Group(subviews: content) { cells in
                    ForEach(cells.indices, id: \.self) { index in
                        if index > 0 {
                            Rectangle()
                                .fill(Theme.hairline)
                                .frame(width: Theme.Line.hairline)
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
