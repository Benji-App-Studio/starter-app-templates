import SwiftUI

/// "Mood Distribution": the most common mood large in a circle of its colour, then all five moods
/// with their share of the cards.
struct DistributionCard: View {
    /// The period's cards, oldest first.
    let checkIns: [CheckIn]

    var body: some View {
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
                let top = top
                Image(top.image)
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Size.distributionCircle * 0.2)
                    .frame(width: Theme.Size.distributionCircle, height: Theme.Size.distributionCircle)
                    .background(top.color.opacity(0.85), in: .circle)
                    .accessibilityHidden(true)
                VStack(spacing: 2) {
                    Text("Most often \(top.word)")
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                    Text(checkIns.count == 1 ? "1 check-in in total" : "\(checkIns.count) check-ins in total")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .accessibilityElement(children: .combine)
                HStack(spacing: 0) {
                    ForEach(Mood.allCases) { mood in
                        VStack(spacing: Theme.Spacing.xxs) {
                            Image(mood.image)
                                .resizable()
                                .scaledToFit()
                                .frame(height: Theme.Size.smallIcon)
                            Text(share(mood), format: .percent.precision(.fractionLength(0)))
                                .font(Theme.Typeface.captionBold)
                                .foregroundStyle(mood == top ? Theme.ink : Theme.secondary)
                                .monospacedDigit()
                        }
                        .frame(maxWidth: .infinity)
                        .opacity(count(mood) == 0 ? 0.45 : 1)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(mood.word), \(Int((share(mood) * 100).rounded())) percent")
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
        }
        .card()
    }

    private func count(_ mood: Mood) -> Int { checkIns.count { $0.moodValue == mood } }
    private func share(_ mood: Mood) -> Double { Double(count(mood)) / Double(max(checkIns.count, 1)) }

    /// The most common mood; when two share the lead, the one felt last.
    private var top: Mood {
        let most = Mood.allCases.map(count).max() ?? 0
        return checkIns.last { count($0.moodValue) == most }?.moodValue ?? .okay
    }
}
