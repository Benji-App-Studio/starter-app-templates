import SwiftUI

/// A skill's score out of 100: a ring around the skill's clay emblem, the score in its colour and
/// the name.
struct SkillGauge: View {
    let category: SkillCategory
    let score: Int

    @State private var drawn = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Ring over its name normally; a row at accessibility sizes, where the grid has one column.
    private var gaugeLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
            : AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
    }

    var body: some View {
        gaugeLayout {
            ZStack {
                Circle().stroke(Theme.track, lineWidth: Theme.Stroke.gauge)
                Circle()
                    .trim(from: 0, to: drawn ? Double(score) / 100 : 0)
                    .stroke(category.color, style: StrokeStyle(lineWidth: Theme.Stroke.gauge, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(decorative: category.emblem)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.gauge / 2, height: Theme.Size.gauge / 2)
            }
            .frame(width: Theme.Size.gauge, height: Theme.Size.gauge)
            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .center, spacing: 0) {
                Text("\(score)")
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(category.color)
                Text(category.title)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .center)
        .onAppear { drawn = true }
        .motion(Motion.draw, value: drawn)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(category.title), \(score) of 100")
        .accessibilityIdentifier("gauge-\(category.rawValue)")
    }
}
