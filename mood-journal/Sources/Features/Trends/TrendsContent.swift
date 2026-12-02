import SwiftUI

/// What the range adds up to. It always keeps its shape: with fewer than two days the mood line
/// still shows its washes and dates, the empty slot to write today sits right under it, and the
/// figures, the mix and the tags wait with what they will show.
struct TrendsContent: View {
    let checkIns: [CheckIn]
    /// Every logged day, ascending, for the streaks.
    let allDays: [String]
    let range: TrendRange
    let today: String
    let onCheckIn: () -> Void

    var body: some View {
        let average = checkIns.isEmpty ? nil : Double(checkIns.map(\.score).reduce(0, +)) / Double(checkIns.count)
        let counts = Dictionary(grouping: checkIns, by: \.mood).mapValues(\.count)
        let frequent = TagStat.stats(for: checkIns).filter { $0.count >= 2 }
        let lifts = frequent.sorted { $0.averageScore != $1.averageScore ? $0.averageScore > $1.averageScore : $0.tag < $1.tag }.prefix(3)
        let weighs = frequent.sorted { $0.averageScore != $1.averageScore ? $0.averageScore < $1.averageScore : $0.tag < $1.tag }.prefix(3)
        let mostCount = (lifts + weighs).map(\.count).max() ?? 1

        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                TrendLine(points: TrendPoint.points(for: checkIns, range: range, today: today), range: range, today: today)
                if checkIns.count < 2 {
                    startLine
                }
            }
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
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    AdaptiveStack(verticalAlignment: .top, spacing: Theme.Spacing.xl) {
                        TagColumn(title: "Lifts you", stats: Array(lifts), mostCount: mostCount)
                        TagColumn(title: "Weighs on you", stats: Array(weighs), mostCount: mostCount)
                    }
                }
            }
        }
    }

    /// Under a line that cannot be drawn yet: today's empty slot, or, once today is written, when
    /// the line will start.
    @ViewBuilder private var startLine: some View {
        if allDays.contains(today) {
            Text("One day so far. Tomorrow's check-in draws the first line.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            BlankDayRow(
                day: today,
                title: "Check in today",
                detail: checkIns.isEmpty ? "Two days draw the first line" : "One more day draws the first line",
                action: onCheckIn
            )
        }
    }
}
