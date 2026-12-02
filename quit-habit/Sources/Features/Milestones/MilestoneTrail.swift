import SwiftUI

/// Milestones on one vertical line that fills with time. Each row draws its own half-segments above
/// and below its node, so rows grow with Dynamic Type and the line stays continuous; the segment
/// toward the next marker fills with the run's progress.
struct MilestoneTrail: View {
    let milestones: [Milestone]
    let progress: MilestoneProgress
    let startedAt: Date
    let now: Date
    let labels: TrailLabels
    /// What each marker is worth at the run's rates, shown under its line when given.
    var worth: ((Milestone) -> String)?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(milestones.enumerated(), id: \.element.id) { index, milestone in
                MilestoneTrailRow(
                    milestone: milestone,
                    state: state(at: index),
                    topFill: progress.topFill(at: index),
                    bottomFill: progress.bottomFill(at: index),
                    isLast: index == milestones.count - 1,
                    reachDate: startedAt.addingTimeInterval(milestone.after),
                    now: now,
                    labels: labels,
                    worth: worth?(milestone)
                )
            }
        }
    }

    private func state(at index: Int) -> TrailNodeState {
        if index < progress.reached.count { return .reached }
        return index == progress.nextIndex ? .next : .locked
    }
}
