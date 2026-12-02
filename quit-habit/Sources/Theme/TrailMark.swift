import SwiftUI

/// The drawn object for empty states: a short stretch of trail with the start marked in green and
/// the first milestone waiting in gold.
struct TrailMark: View {
    var body: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(Theme.goldWash)
                .strokeBorder(Theme.gold, lineWidth: Theme.Stroke.node)
                .frame(width: Theme.Size.trailNextNode, height: Theme.Size.trailNextNode)
            Rectangle()
                .fill(Theme.sunken)
                .frame(width: Theme.Size.trailLine, height: Theme.Spacing.xl)
            Circle()
                .fill(Theme.surface)
                .strokeBorder(Theme.sunken, lineWidth: Theme.Stroke.node)
                .frame(width: Theme.Size.trailNode, height: Theme.Size.trailNode)
            Rectangle()
                .fill(Theme.accent)
                .frame(width: Theme.Size.trailLine, height: Theme.Spacing.xl)
            Circle()
                .fill(Theme.accent)
                .frame(width: Theme.Size.trailNode, height: Theme.Size.trailNode)
        }
        .accessibilityHidden(true)
    }
}
