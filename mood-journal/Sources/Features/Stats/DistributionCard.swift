import SwiftUI

/// "Mood Distribution": the most common mood large, its share, the total, and a bar per mood.
struct DistributionCard: View {
    let checkIns: [CheckIn]

    var body: some View {
        let counts = Mood.allCases.map { mood in checkIns.filter { $0.moodValue == mood }.count }
        let total = max(checkIns.count, 1)
        let top = Mood(clamping: counts.indices.max { counts[$0] < counts[$1] } ?? 2)
        VStack(spacing: Theme.Spacing.md) {
            SectionHeader(title: "Mood Distribution")
            if checkIns.isEmpty {
                Text("No check-ins in this period")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(minHeight: 80)
            } else {
                ZStack {
                    Circle().fill(top.color.opacity(0.25))
                    Image(top.image)
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Spacing.lg)
                }
                .frame(width: 150, height: 150)
                .accessibilityHidden(true)
                Text("\(top.word) \(Double(counts[top.rawValue]) / Double(total), format: .percent.precision(.fractionLength(0)))")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(checkIns.count == 1 ? "1 check-in in total" : "\(checkIns.count) check-ins in total")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                    ForEach(Mood.allCases) { mood in
                        VStack(spacing: Theme.Spacing.xxs) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(mood.color)
                                .frame(height: max(6, 70 * Double(counts[mood.rawValue]) / Double(total)))
                            Image(mood.image)
                                .resizable()
                                .frame(width: 24, height: 24)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement()
                        .accessibilityLabel("\(mood.word), \(counts[mood.rawValue])")
                    }
                }
                .frame(height: 100, alignment: .bottom)
            }
        }
        .card()
    }
}
