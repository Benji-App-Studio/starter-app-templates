import SwiftUI

/// The free days as a thread with three knots: today, a day to decide, and the first payment, each with
/// its real date.
struct TrialLine: View {
    let milestones: [TrialMilestone]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(milestones) { milestone in
                    VStack(alignment: .leading, spacing: 2) { words(of: milestone) }
                }
            }
            .card()
        } else {
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                ForEach(Array(milestones.enumerated()), id: \.element.id) { index, milestone in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(spacing: 0) {
                            Circle()
                                .fill(index == 0 ? Theme.accent : Theme.surface)
                                .overlay { Circle().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected) }
                                .frame(width: 14, height: 14)
                            if index < milestones.count - 1 {
                                // The thread to the next knot.
                                Rectangle()
                                    .fill(Theme.accent.opacity(0.35))
                                    .frame(height: 2)
                                    .padding(.trailing, -Theme.Spacing.xs)
                            }
                        }
                        words(of: milestone)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .card()
        }
    }

    @ViewBuilder private func words(of milestone: TrialMilestone) -> some View {
        Text(milestone.title)
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.ink)
        Text(milestone.detail)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
