import SwiftUI

/// One breath, large: the folded strip with the word and the seconds under each fold.
struct PatternLabels: View {
    let exercise: Exercise
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PatternStrip(exercise: exercise, isSingle: true)
                .frame(height: 34)
            if typeSize.isAccessibilitySize {
                Text(exercise.patternText).font(Theme.Typeface.callout).frame(maxWidth: .infinity, alignment: .leading)
            } else {
                GeometryReader { proxy in
                    let widths = PatternStrip.widths(of: exercise.phases, total: proxy.size.width)
                    HStack(spacing: 0) {
                        ForEach(Array(exercise.phases.enumerated()), id: \.offset) { index, phase in
                            VStack(spacing: 0) {
                                Text(Formats.beat(phase.seconds)).font(Theme.Typeface.headline.monospacedDigit())
                                Text(phase.label ?? phase.kind.short.capitalized)
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .frame(width: widths[index])
                        }
                    }
                }
                .frame(height: 42)
                .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
        .foregroundStyle(Theme.ink)
        .accessibilityElement()
        .accessibilityLabel(exercise.patternText)
    }
}
