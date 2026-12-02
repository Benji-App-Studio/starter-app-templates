import SwiftUI

/// Three figures on the page (no cards), then the week's chart. At the largest text sizes the
/// figures stack, so none of them is squeezed.
struct NightsSummary: View {
    let sessions: [NightSession]

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let bars = NightCalendar.lastSevenNights(sessions)
        let stats = WeekStats(bars: bars, sessions: sessions)
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.lg))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))

        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            layout {
                StatFigure(
                    value: "\(stats.nights)",
                    number: Double(stats.nights),
                    label: stats.nights == 1 ? "night this week" : "nights this week"
                )
                StatFigure(
                    value: stats.nights > 0 ? NightFormat.duration(Double(stats.averageMinutes) * 60) : "—",
                    number: Double(stats.averageMinutes),
                    label: "average night",
                    spokenValue: stats.nights > 0 ? nil : "No nights this week"
                )
                StatFigure(
                    value: stats.restedPercent.map { "\($0)%" } ?? "—",
                    number: Double(stats.restedPercent ?? 0),
                    label: "woke up rested",
                    spokenValue: stats.restedPercent == nil ? "No nights rated yet" : nil
                )
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Listening, last 7 nights")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
                if stats.nights > 0 {
                    NightsChart(bars: bars)
                } else {
                    QuietWeek { model.tab = .mix }
                }
            }
        }
    }
}
