import Charts
import SwiftUI

/// Total training days, the streak, total time and a bar per day for the last two weeks. The
/// bars grow once when the card first appears.
struct TrainingStatsCard: View {
    let stats: TrainingStats

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                figure("Total Training Days", "\(stats.totalDays)")
                Divider().frame(height: Theme.Size.tapTarget)
                figure("Training Days Streak", "\(stats.streak)")
            }
            Divider()
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) { timeLabels }
                VStack(alignment: .leading, spacing: 2) { timeLabels }
            }
            if stats.totalSeconds == 0 {
                Text("Finish a routine and your minutes show up here.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.chart, alignment: .center)
                    .multilineTextAlignment(.center)
            } else {
                Chart(stats.recentDays) { day in
                    BarMark(x: .value("Day", day.day, unit: .day), y: .value("Minutes", grown ? day.minutes : 0), width: .ratio(0.55))
                        .foregroundStyle(Theme.accent)
                        .clipShape(.rect(cornerRadius: 3))
                }
                .chartYScale(domain: 0...max(4, (stats.recentDays.map(\.minutes).max() ?? 0).rounded(.up)))
                .chartYAxis {
                    AxisMarks(position: .trailing, values: .automatic(desiredCount: 4)) { _ in
                        AxisGridLine().foregroundStyle(Theme.hairline)
                        AxisValueLabel().foregroundStyle(Theme.muted)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 4)) { _ in
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated), centered: true).foregroundStyle(Theme.muted)
                    }
                }
                .chartYAxisLabel("min", position: .topTrailing)
                .frame(height: Theme.Size.chart)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .accessibilityLabel("Minutes trained per day over the last two weeks")
                .onAppear {
                    withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { grown = true }
                }
            }
        }
        .card()
    }

    @ViewBuilder private var timeLabels: some View {
        Text("Total Training Time").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
        Text(TrainingStats.hoursAndMinutes(stats.totalSeconds))
            .font(Theme.Typeface.callout.monospacedDigit())
            .foregroundStyle(Theme.muted)
            .contentTransition(.numericText())
    }

    private func figure(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
