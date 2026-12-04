import SwiftUI

struct GoalTimelineRow: View {
    let goal: Goal
    let progress: Double
    let currencyCode: String
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(spacing: 0) {
                Circle()
                    .fill(progress >= 1 ? goal.category.tint : Theme.sunken)
                    .frame(width: Theme.Size.timelineNode, height: Theme.Size.timelineNode)
                    .padding(.top, Theme.Spacing.xxs)
                if !isLast {
                    Theme.hairline.frame(width: Theme.Stroke.selected)
                }
            }
            .frame(width: Theme.Size.timelineRail)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(goal.title(currencyCode: currencyCode))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(progress >= 1 ? Theme.ink : Theme.secondary)
                HStack(spacing: Theme.Spacing.xs) {
                    ProgressBar(value: progress, tint: goal.category.tint)
                    Text("\(Int(progress * 100))%")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                }
            }
            .padding(.bottom, Theme.Spacing.lg)
        }
        .accessibilityElement(children: .combine)
    }
}
