import SwiftUI

/// The home hero: seven arcs, one per weekday, that fill in chalk amber on days you trained, around
/// the count of sessions this week against the goal.
struct WeekRing: View {
    /// Monday…Sunday: true when a workout was finished that day.
    let days: [Bool]
    let goal: Int
    let todayIndex: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let letters = ["M", "T", "W", "T", "F", "S", "S"]
    private static let gapDegrees = 14.0

    private var count: Int { days.count(where: \.self) }
    private var reached: Bool { count >= goal }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ZStack {
                ForEach(days.indices, id: \.self) { index in
                    RingSegment(index: index, count: days.count, gap: Self.gapDegrees)
                        .stroke(index == todayIndex ? Theme.hairline : Theme.raised, style: stroke)
                    RingSegment(index: index, count: days.count, gap: Self.gapDegrees)
                        .trim(from: 0, to: days[index] ? 1 : 0)
                        .stroke(Theme.accent, style: stroke)
                }
                .padding(Theme.Size.weekRingStroke / 2)

                VStack(spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                        Text(count, format: .number)
                            .font(Theme.Typeface.numeral)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(value: Double(count)))
                        Text("/\(goal)")
                            .font(Theme.Typeface.numeralSmall)
                            .foregroundStyle(Theme.muted)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.number)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    Text(reached ? "Goal reached" : "This week")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(reached ? Theme.accent : Theme.muted)
                }
                .padding(Theme.Size.weekRingStroke * 2)
            }
            .frame(width: Theme.Size.weekRing, height: Theme.Size.weekRing)
            .animation(reduceMotion ? nil : Motion.step, value: days)

            HStack(spacing: 0) {
                ForEach(Self.letters.indices, id: \.self) { index in
                    Text(Self.letters[index])
                        .font(index == todayIndex ? Theme.Typeface.label : Theme.Typeface.caption)
                        .foregroundStyle(days[index] ? Theme.accent : index == todayIndex ? Theme.ink : Theme.muted)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(width: Theme.Size.weekRing)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Week ring")
        .accessibilityValue("\(count) of \(goal) sessions this week")
    }

    private var stroke: StrokeStyle {
        StrokeStyle(lineWidth: Theme.Size.weekRingStroke, lineCap: .round)
    }
}
