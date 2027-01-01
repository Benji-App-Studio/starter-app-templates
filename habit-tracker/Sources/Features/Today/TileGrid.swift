import SwiftUI

/// Tiles in equal columns. The tiles of a row are as tall as the tallest one, and a tile that changes
/// its place moves there.
struct TileGrid: Layout {
    let columns: Int
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320
        let heights = rowHeights(width: width, subviews: subviews)
        return CGSize(width: width, height: heights.reduce(0, +) + spacing * CGFloat(max(0, heights.count - 1)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let side = tileWidth(bounds.width)
        var y = bounds.minY
        for (row, height) in rowHeights(width: bounds.width, subviews: subviews).enumerated() {
            for column in 0..<columns where row * columns + column < subviews.count {
                subviews[row * columns + column].place(
                    at: CGPoint(x: bounds.minX + CGFloat(column) * (side + spacing), y: y),
                    proposal: ProposedViewSize(width: side, height: height)
                )
            }
            y += height + spacing
        }
    }

    private func tileWidth(_ width: CGFloat) -> CGFloat {
        (width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
    }

    private func rowHeights(width: CGFloat, subviews: Subviews) -> [CGFloat] {
        let side = tileWidth(width)
        let heights = subviews.map { $0.sizeThatFits(ProposedViewSize(width: side, height: nil)).height }
        return stride(from: 0, to: heights.count, by: columns).map { start in
            heights[start..<min(start + columns, heights.count)].max() ?? 0
        }
    }
}
