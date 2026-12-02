import SwiftUI

/// Sizes the ring to the largest square it is offered and gives the centre labels (the second
/// subview) the square inscribed in the hole, so they never touch the arc or the marker.
nonisolated struct RingLabelLayout: Layout {
    var stroke: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let width = proposal.width ?? 300
        let height = proposal.height ?? width
        let side = min(width, height)
        return CGSize(width: side, height: side)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let side = min(bounds.width, bounds.height)
        let square = CGRect(x: bounds.midX - side / 2, y: bounds.midY - side / 2, width: side, height: side)
        let center = CGPoint(x: square.midX, y: square.midY)
        let labelSide = RingGeometry(in: square, stroke: stroke).labelSide
        for (index, subview) in subviews.enumerated() {
            let size = index == 0 ? side : labelSide
            subview.place(at: center, anchor: .center, proposal: ProposedViewSize(width: size, height: size))
        }
    }
}
