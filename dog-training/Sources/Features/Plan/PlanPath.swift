import SwiftUI

/// The winding road of steps: nodes swing left and right along a dashed line, with a level marker
/// every few steps.
struct PlanPath: View {
    let nodes: [PlanNode]
    let progress: TrainingProgress
    let currentIndex: Int
    let isEntitled: Bool
    let onTap: (Int) -> Void

    /// Horizontal swing of each node, as a fraction of the half width.
    private static let swing: [CGFloat] = [0, 0.55, 0.8, 0.55, 0, -0.55, -0.8, -0.55]

    var body: some View {
        GeometryReader { proxy in
            let half = proxy.size.width / 2
            ZStack(alignment: .top) {
                road(width: proxy.size.width)
                VStack(spacing: 0) {
                    ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                        VStack(spacing: 0) {
                            if index > 0, index % TrainingPlan.levelSize == 0 {
                                LevelMarker(level: index / TrainingPlan.levelSize + 1)
                            }
                            PathNodeView(node: node, state: state(of: index), remaining: node.remaining(in: progress)) {
                                onTap(index)
                            }
                            .offset(x: half * 0.5 * Self.swing[index % Self.swing.count])
                            .id(node.id)
                        }
                        .frame(height: rowHeight(index))
                    }
                }
            }
        }
        .frame(height: nodes.indices.reduce(0) { $0 + rowHeight($1) })
    }

    private func rowHeight(_ index: Int) -> CGFloat {
        let base = Theme.Size.pathNode + Theme.Spacing.section + Theme.Spacing.lg
        return index > 0 && index % TrainingPlan.levelSize == 0 ? base + Theme.Size.tapTarget + Theme.Spacing.md : base
    }

    private func state(of index: Int) -> PathNodeState {
        if nodes[index].isDone(in: progress) { return .done }
        if !nodes[index].isFree && !isEntitled { return .pro }
        return index == currentIndex ? .current : .locked
    }

    /// A dashed line through every node centre.
    private func road(width: CGFloat) -> some View {
        Path { path in
            var y: CGFloat = 0
            for index in nodes.indices {
                let height = rowHeight(index)
                let markerOffset: CGFloat = index > 0 && index % TrainingPlan.levelSize == 0 ? Theme.Size.tapTarget + Theme.Spacing.md : 0
                let point = CGPoint(x: width / 2 + width / 4 * Self.swing[index % Self.swing.count],
                                    y: y + markerOffset + (height - markerOffset) / 2 - Theme.Spacing.md)
                if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
                y += height
            }
        }
        .stroke(Theme.track, style: StrokeStyle(lineWidth: Theme.Stroke.path, lineCap: .round, lineJoin: .round, dash: [2, 12]))
        .accessibilityHidden(true)
    }
}
