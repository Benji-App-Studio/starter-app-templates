import SwiftUI

/// "Mood Distribution": the most common mood in one large circle of its colour, with its face,
/// word and share inside, and the total under it.
struct DistributionCard: View {
    let checkIns: [CheckIn]

    var body: some View {
        let counts = Mood.allCases.map { mood in checkIns.filter { $0.moodValue == mood }.count }
        let total = max(checkIns.count, 1)
        let top = Mood(clamping: counts.indices.max { counts[$0] < counts[$1] } ?? 2)
        let share = Double(counts[top.rawValue]) / Double(total)
        VStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                SectionHeader(title: "Mood Distribution", color: Theme.plum)
                Text("The moods you have more often")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.ink.opacity(0.8))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if checkIns.isEmpty {
                Text("No check-ins in this period")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(minHeight: 80)
            } else {
                VStack(spacing: Theme.Spacing.xxs) {
                    Image(top.image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.distributionCircle * 0.45)
                    Text(top.word)
                        .font(Theme.Typeface.caption)
                    Text(share, format: .percent.precision(.fractionLength(0)))
                        .font(Theme.Typeface.headline)
                }
                .foregroundStyle(.white)
                .frame(width: Theme.Size.distributionCircle, height: Theme.Size.distributionCircle)
                .background(top.color, in: .circle)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Most often \(top.word), \(Int((share * 100).rounded())) percent")
                Text(checkIns.count == 1 ? "1 check-in in total" : "\(checkIns.count) check-ins in total")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .card()
    }
}
