import SwiftUI

/// The last eight weeks as eight dots, this one last.
struct EightWeeks: View {
    let weeks: [WeekRate]
    let ink: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Last eight weeks")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 0) {
                ForEach(weeks) { week in
                    VStack(spacing: 6) {
                        LevelDot(level: week.rate, ink: ink, size: 32)
                        Text(week.rate?.formatted(.percent.precision(.fractionLength(0))) ?? " ")
                            .font(Theme.Typeface.micro)
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("Week of \(week.start.start.formatted(.dateTime.month(.wide).day()))"))
                    .accessibilityValue(LevelWords.describe(week.rate))
                }
            }
            HStack {
                if let first = weeks.first { Text(first.start.start, format: .dateTime.month().day()) }
                Spacer()
                Text("This week")
            }
            .font(Theme.Typeface.micro)
            .foregroundStyle(Theme.secondary)
            .accessibilityHidden(true)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .card()
    }
}
