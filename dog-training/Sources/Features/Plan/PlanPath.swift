import SwiftUI

/// The plan as a sand trail that winds from step to step, with things of the park beside it. Biscuit stands on
/// the step that is next. When it is done he trots to the one after it and leaves his paw prints on the way.
struct PlanPath: View {
    let nodes: [PlanNode]
    let progress: TrainingProgress
    let currentIndex: Int
    let isEntitled: Bool
    /// Nothing lies over the page: only then does Biscuit set off.
    let isVisible: Bool
    let onTap: (Int) -> Void
    /// Called with the step he is going to, so the page can follow him.
    let onWalk: (Int) -> Void
    let onArrived: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The step he stands on, or comes from.
    @State private var stop: Int?
    @State private var walked = 0.0
    @State private var isTrotting = false
    @ScaledMetric(relativeTo: .callout) private var textRoom = 84.0

    /// Horizontal swing of each stop, as a part of a quarter of the width.
    private static let swing: [CGFloat] = [0, 0.75, 1, 0.55, -0.2, -0.85, -1, -0.5]
    private static let props: [(art: String, width: CGFloat)] = [
        ("prop-tree", 104), ("prop-daisies", 58), ("prop-hydrant", 48), ("prop-bench", 92), ("prop-flowers", 62), ("prop-kennel", 98),
        ("prop-leaves", 60), ("prop-fence", 100), ("prop-ball", 34),
    ]

    private var here: Int { min(stop ?? currentIndex, max(nodes.count - 1, 0)) }

    var body: some View {
        GeometryReader { proxy in
            let trail = Trail(stops: nodes.indices.map { center($0, width: proxy.size.width) })
            ZStack(alignment: .topLeading) {
                ForEach(nodes.indices.dropLast(), id: \.self) { index in
                    trail.path(from: index).stroke(Theme.sandEdge, style: StrokeStyle(lineWidth: 40, lineCap: .round))
                }
                ForEach(nodes.indices.dropLast(), id: \.self) { index in
                    trail.path(from: index).stroke(Theme.sand, style: StrokeStyle(lineWidth: 34, lineCap: .round))
                }
                ForEach(nodes.indices.dropLast().filter { $0 < here || ($0 == here && isTrotting) }, id: \.self) { index in
                    PawPrints(trail: trail, index: index, walked: index < here ? 1 : walked)
                }
                ForEach(nodes.indices, id: \.self) { index in
                    let prop = Self.props[index % Self.props.count]
                    Image(prop.art)
                        .resizable()
                        .scaledToFit()
                        .frame(width: prop.width)
                        .position(x: propSide(index) ? prop.width / 2 - 4 : proxy.size.width - prop.width / 2 + 4,
                                  y: trail.stops[index].y + 26)
                        .accessibilityHidden(true)
                }
                VStack(spacing: 0) {
                    ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                        VStack(spacing: 0) {
                            if startsLevel(index) {
                                LevelMarker(level: index / TrainingPlan.levelSize + 1)
                                    .frame(height: Self.markerRoom, alignment: .top)
                            }
                            PathNodeView(node: node, state: state(of: index), isPaid: !node.isFree && !isEntitled, remaining: node.remaining(in: progress)) { onTap(index) }
                                .offset(x: proxy.size.width / 4 * Self.swing[index % Self.swing.count])
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: rowHeight(index), alignment: .top)
                        .id(node.id)
                    }
                }
                if currentIndex < nodes.count || isTrotting {
                    TrailWalker(trail: trail, index: here, walked: walked, pose: nodes[here].pose, isTrotting: isTrotting)
                }
            }
        }
        .frame(height: nodes.indices.reduce(0) { $0 + rowHeight($1) })
        .task(id: Way(to: currentIndex, isVisible: isVisible, plan: nodes.map(\.id))) { await walk() }
    }

    private struct Way: Equatable {
        let to: Int
        let isVisible: Bool
        let plan: [String]
    }

    private func walk() async {
        guard let from = stop else {
            stop = currentIndex
            return
        }
        guard isVisible, from != currentIndex else {
            guard isVisible else { return }
            try? await Task.sleep(for: .seconds(0.6))
            if !Task.isCancelled { onArrived() }
            return
        }
        guard currentIndex > from, !reduceMotion else {
            stop = currentIndex
            onArrived()
            return
        }
        // The page comes back into view first.
        try? await Task.sleep(for: .seconds(0.45))
        guard !Task.isCancelled else { return }
        let goal = min(currentIndex, nodes.count - 1)
        // Past steps that are done already he goes on without a rest.
        let isLong = goal - from > 1
        let takes = isLong ? Motion.trailPassTakes : Motion.trailTakes
        isTrotting = from < goal
        while let now = stop, now < goal, !Task.isCancelled {
            onWalk(now + 1)
            withAnimation(isLong ? Motion.trailPass : Motion.trail) { walked = 1 }
            try? await Task.sleep(for: takes)
            // Something came over the page: he goes this way again when it has gone.
            if !Task.isCancelled { stop = now + 1 }
            walked = 0
        }
        isTrotting = false
        if !Task.isCancelled {
            stop = currentIndex
            onArrived()
        }
    }

    // MARK: Layout

    private static let markerRoom: CGFloat = 60

    private func startsLevel(_ index: Int) -> Bool { index > 0 && index.isMultiple(of: TrainingPlan.levelSize) }

    private func rowHeight(_ index: Int) -> CGFloat {
        Theme.Size.pathNode + textRoom + (startsLevel(index) ? Self.markerRoom : 0)
    }

    private func center(_ index: Int, width: CGFloat) -> CGPoint {
        let above = (0..<index).reduce(0) { $0 + rowHeight($1) }
        return CGPoint(x: width / 2 + width / 4 * Self.swing[index % Self.swing.count],
                       y: above + (startsLevel(index) ? Self.markerRoom : 0) + Theme.Size.pathNode / 2)
    }

    /// The side away from the stop: true is the left.
    private func propSide(_ index: Int) -> Bool {
        let swing = Self.swing[index % Self.swing.count]
        return swing == 0 ? index.isMultiple(of: 16) : swing > 0
    }

    private func state(of index: Int) -> PathNodeState {
        if index == here, !isTrotting, currentIndex < nodes.count { return .current }
        if nodes[index].isDone(in: progress) { return .done }
        return !nodes[index].isFree && !isEntitled ? .pro : .locked
    }
}
