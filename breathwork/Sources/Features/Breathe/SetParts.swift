import SwiftUI

/// The steps of a set: each breath with its strip and its minutes.
struct SetParts: View {
    let plan: SessionPlan

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(Array(plan.segments.enumerated()), id: \.offset) { index, segment in
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(index + 1). \(segment.exercise.name)").font(Theme.Typeface.headline)
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(Formats.minutes(max(1, Int((segment.seconds / 60).rounded()))))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    PatternStrip(exercise: segment.exercise).frame(height: 22)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .foregroundStyle(Theme.ink)
    }
}
