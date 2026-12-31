import SwiftUI

/// One step of a vertical timeline: a round node with a symbol, a rail down to the next step, and a
/// title with a detail line. The last step's rail fades out. Used by the trial timeline and
/// "Your first 30 days".
struct MilestoneRow: View {
    let symbol: String
    let title: String
    let detail: String
    var tint: Color = Theme.select
    var isLast = false

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            ZStack(alignment: .top) {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [tint.opacity(Theme.Opacity.disabled), tint.opacity(isLast ? 0 : Theme.Opacity.disabled)],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: Theme.Size.milestoneRail)
                    .padding(.top, Theme.Size.milestoneNode / 2)
                Image(systemName: symbol)
                    .font(Theme.Icon.bar)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.milestoneNode, height: Theme.Size.milestoneNode)
                    .background(tint, in: .circle)
            }
            .frame(width: Theme.Size.milestoneNode)
            .frame(maxHeight: .infinity, alignment: .top)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
