import SwiftUI

/// The whole trail at a glance, inside the counter panel: the start, then all ten markers as stops on
/// one line, with each stretch between them filling in trail green as the run gets there. The next
/// marker is the one gold stop. The stops are evenly spaced (a route map, not a time scale), so the
/// day-one stretches stay as readable as the long ones. Drawn only; the panel speaks for it.
struct TrailRoute: View {
    let progress: MilestoneProgress
    var isStarted = true

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: 0) {
                Circle()
                    .fill(isStarted ? Theme.accent : Theme.surface)
                    .strokeBorder(isStarted ? Theme.accent : Theme.sunken, lineWidth: Theme.Stroke.progress)
                    .frame(width: Theme.Size.routeStart, height: Theme.Size.routeStart)
                ForEach(Milestone.all.indices, id: \.self) { index in
                    MeterBar(value: fill(at: index), tint: Theme.accent, height: Theme.Size.trailLine)
                    RouteNode(state: state(at: index))
                }
            }
            .frame(height: Theme.Size.routeNextNode)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(isStarted ? "Start" : "Today")
                Spacer(minLength: Theme.Spacing.xs)
                Text(Milestone.all.last?.title ?? "")
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .lineLimit(1)
        }
        .accessibilityHidden(true)
    }

    /// The stretch leading into marker `index`: full once reached, the run's progress if it is next.
    private func fill(at index: Int) -> Double {
        guard isStarted else { return 0 }
        if index < progress.reached.count { return 1 }
        return index == progress.nextIndex ? progress.progress : 0
    }

    private func state(at index: Int) -> TrailNodeState {
        if isStarted, index < progress.reached.count { return .reached }
        return index == progress.nextIndex ? .next : .locked
    }
}
