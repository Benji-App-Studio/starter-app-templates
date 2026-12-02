import SwiftUI

/// One marker: its title and line, and on the right the date or time to it. At accessibility text
/// sizes the date moves under the line instead of squeezing it.
struct MilestoneTrailRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let milestone: Milestone
    let state: TrailNodeState
    let topFill: Double
    let bottomFill: Double
    let isLast: Bool
    let reachDate: Date
    let now: Date
    let labels: TrailLabels

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
        layout {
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
