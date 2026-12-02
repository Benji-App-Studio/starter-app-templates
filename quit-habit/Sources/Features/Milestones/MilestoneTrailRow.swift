import SwiftUI

struct MilestoneTrailRow: View {
    let milestone: Milestone
    let state: TrailNodeState
    let topFill: Double
    let bottomFill: Double
    let isLast: Bool
    let reachDate: Date
    let now: Date
    let labels: TrailLabels

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(milestone.title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(state == .locked ? Theme.secondary : Theme.ink)
                Text(milestone.body)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            TrailRowDetail(state: state, reachDate: reachDate, now: now, labels: labels)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.trailRow)
        .padding(.leading, Theme.Size.trailRail + Theme.Spacing.md)
        .background(alignment: .leading) {
            TrailRail(state: state, topFill: topFill, bottomFill: bottomFill, isLast: isLast)
                .frame(width: Theme.Size.trailRail)
        }
        .accessibilityElement(children: .combine)
    }
}
