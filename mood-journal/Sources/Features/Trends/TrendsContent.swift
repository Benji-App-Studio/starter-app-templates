import SwiftUI

/// Trends with at least two check-ins in the range.
struct TrendsContent: View {
    let checkIns: [CheckIn]
    /// Every logged day, ascending, for the streaks.
    let allDays: [String]
    let range: TrendRange
    let today: String

    var body: some View {
        let average = Double(checkIns.map(\.score).reduce(0, +)) / Double(checkIns.count)
        let counts = Dictionary(grouping: checkIns, by: \.mood).mapValues(\.count)
        let frequent = TagStat.stats(for: checkIns).filter { $0.count >= 2 }
        let lifts = frequent.sorted { $0.averageScore != $1.averageScore ? $0.averageScore > $1.averageScore : $0.tag < $1.tag }.prefix(3)
        let weighs = frequent.sorted { $0.averageScore != $1.averageScore ? $0.averageScore < $1.averageScore : $0.tag < $1.tag }.prefix(3)

        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            TrendLine(points: TrendPoint.points(for: checkIns, range: range, today: today), range: range, today: today)
            TrendFigures(
                average: average,
                streak: Streak.current(days: Set(allDays), today: today),
                best: Streak.longest(daysAscending: allDays)
            )
            MoodMix(counts: counts)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                SectionLabel(title: "What travels with your days")
                if frequent.isEmpty {
                    Text("Tag a few more days and this shows what lifts you and what weighs on you.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                } else {
                    AdaptiveStack(verticalAlignment: .top, spacing: Theme.Spacing.xl) {
                        TagColumn(title: "Lifts you", stats: Array(lifts))
                        TagColumn(title: "Weighs on you", stats: Array(weighs))
                    }
                }
            }
        }
    }
}
