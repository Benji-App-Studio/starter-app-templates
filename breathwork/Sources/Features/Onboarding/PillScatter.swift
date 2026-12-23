import SwiftUI

/// Places the benefit pills. Floating: a loose cloud of staggered pairs with room between every
/// pill. Piled: packed into rows from the bottom up, as if they had fallen. Changing `piled`
/// inside an animation moves each pill from one place to the other.
struct PillScatter: Layout {
    var piled: Bool
    /// Left-right nudge for each floating row, as a fraction of the width.
    private let stagger: [CGFloat] = [-0.04, 0.05, -0.02, 0.04]
    private let rowHeight: CGFloat = 60

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = CGFloat((subviews.count + 1) / 2)
        return CGSize(width: proposal.width ?? 340, height: rows * rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let centers = piled ? pile(sizes, in: bounds) : cloud(sizes, in: bounds)
        for index in subviews.indices {
            subviews[index].place(at: centers[index], anchor: .center, proposal: .init(sizes[index]))
        }
    }

    private func cloud(_ sizes: [CGSize], in bounds: CGRect) -> [CGPoint] {
        sizes.indices.map { index in
            let row = index / 2
            let side: CGFloat = index.isMultiple(of: 2) ? -1 : 1
            let x = bounds.midX + side * bounds.width * 0.25 + stagger[row % stagger.count] * bounds.width
            let y = bounds.minY + rowHeight * (CGFloat(row) + 0.5)
            return CGPoint(x: clamp(x, width: sizes[index].width, in: bounds), y: y)
        }
    }

    private func pile(_ sizes: [CGSize], in bounds: CGRect) -> [CGPoint] {
        let spacing: CGFloat = 4
        var rows: [[Int]] = [[]]
        var used: CGFloat = 0
        for index in sizes.indices {
            let width = sizes[index].width
            if !rows[rows.count - 1].isEmpty, used + spacing + width > bounds.width {
                rows.append([])
                used = 0
            }
            used += (rows[rows.count - 1].isEmpty ? 0 : spacing) + width
            rows[rows.count - 1].append(index)
        }
        var centers = Array(repeating: CGPoint.zero, count: sizes.count)
        for (level, row) in rows.enumerated() {
            let total = row.map { sizes[$0].width }.reduce(0, +) + spacing * CGFloat(row.count - 1)
            var x = bounds.midX - total / 2
            let height = row.map { sizes[$0].height }.max() ?? 0
            let y = bounds.maxY - height / 2 - CGFloat(level) * (height + 2)
            for index in row {
                centers[index] = CGPoint(x: clamp(x + sizes[index].width / 2, width: sizes[index].width, in: bounds), y: y)
                x += sizes[index].width + spacing
            }
        }
        return centers
    }

    private func clamp(_ x: CGFloat, width: CGFloat, in bounds: CGRect) -> CGFloat {
        min(max(x, bounds.minX + width / 2), bounds.maxX - width / 2)
    }
}
