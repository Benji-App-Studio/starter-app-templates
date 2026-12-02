import SwiftUI

/// Three figures on the page (no cards), then the week's chart.
struct NightsSummary: View {
    let sessions: [NightSession]

    var body: some View {
        let bars = NightCalendar.lastSevenNights(sessions)
        let stats = WeekStats(bars: bars, sessions: sessions)

        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                StatFigure(
                    value: "\(stats.nights)",
                    number: Double(stats.nights),
                    label: stats.nights == 1 ? "night this week" : "nights this week"
                )
                StatFigure(
                    value: NightFormat.duration(Double(stats.averageMinutes) * 60),
                    number: Double(stats.averageMinutes),
                    label: "average night"
                )
                StatFigure(
                    value: stats.restedPercent.map { "\($0)%" } ?? "—",
                    number: Double(stats.restedPercent ?? 0),
                    label: "woke up rested"
                )
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Listening, last 7 nights")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                NightsChart(bars: bars)
            }
        }
    }
}
