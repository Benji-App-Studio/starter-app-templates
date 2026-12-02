import SwiftUI

/// One marker: its title, its line and what it is worth, and on the right the date or time to it. At
/// accessibility text sizes the date moves under the line instead of squeezing it. On the Milestones
/// tab the next marker sits on a gold wash: that is where the run is heading now.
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
    var worth: String?

    private var isLive: Bool { labels == .live }
    private var isHere: Bool { isLive && state == .next }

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
                if let worth {
                    Text(worth)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(worthTint)
                        .monospacedDigit()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            TrailRowDetail(state: state, reachDate: reachDate, now: now, labels: labels)
        }
        .padding(.horizontal, isLive ? Theme.Spacing.sm : 0)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.trailRow)
        .background {
            if isHere {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .fill(Theme.goldWash)
                    .padding(.vertical, Theme.Spacing.xxs)
            }
        }
        .padding(.leading, Theme.Size.trailRail + Theme.Spacing.md)
        .background(alignment: .leading) {
            TrailRail(state: state, topFill: topFill, bottomFill: bottomFill, isLast: isLast)
                .frame(width: Theme.Size.trailRail)
        }
        .accessibilityElement(children: .combine)
    }

    private var worthTint: Color {
        switch state {
        case .reached: Theme.accentInk
        case .next: Theme.goldInk
        case .locked: Theme.secondary
        }
    }
}
