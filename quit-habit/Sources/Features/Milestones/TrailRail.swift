import SwiftUI

/// One row's piece of the trail: the half-segment above the node, the node, the half-segment below.
struct TrailRail: View {
    let state: TrailNodeState
    let topFill: Double
    let bottomFill: Double
    let isLast: Bool

    var body: some View {
        VStack(spacing: 0) {
            TrailSegment(fill: topFill)
            TrailNode(state: state)
            TrailSegment(fill: bottomFill)
                .opacity(isLast ? 0 : 1)
        }
        .accessibilityHidden(true)
    }
}
