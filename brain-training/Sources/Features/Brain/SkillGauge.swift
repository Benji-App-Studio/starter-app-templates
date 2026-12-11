import SwiftUI

/// A skill's score out of 100 as a small ring with its name.
struct SkillGauge: View {
    let category: SkillCategory
    let score: Int

    @State private var drawn = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                Circle().stroke(Theme.track, lineWidth: Theme.Stroke.gauge)
                Circle()
                    .trim(from: 0, to: drawn ? Double(score) / 100 : 0)
                    .stroke(category.color, style: StrokeStyle(lineWidth: Theme.Stroke.gauge, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(score)")
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }
            .frame(width: Theme.Size.gauge, height: Theme.Size.gauge)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            Text(category.title)
                .font(Theme.Typeface.small.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .onAppear { drawn = true }
        .motion(Motion.draw, value: drawn)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(category.title), \(score) of 100")
        .accessibilityIdentifier("gauge-\(category.rawValue)")
    }
}
