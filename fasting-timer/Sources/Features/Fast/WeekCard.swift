import SwiftUI

/// This week's hours as bars against each day's goal, with a legend.
struct WeekCard: View {
    let fasts: [Fast]
    let running: Fast?

    var body: some View {
        TimelineView(.everyMinute) { context in
            let days = DayHours.week(fasts: fasts, active: running, now: context.date)
            let top = max(Double(days.map(\.goalHours).max() ?? 16), days.map(\.hours).max() ?? 0, 1)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("This week").font(Theme.Typeface.title2).foregroundStyle(Theme.ink)
                HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                    ForEach(days) { day in
                        VStack(spacing: Theme.Spacing.xs) {
                            Text(day.hours > 0 ? "\(Int(day.hours.rounded()))h" : " ")
                                .font(Theme.Typeface.caption.monospacedDigit())
                                .foregroundStyle(Theme.muted)
                            GeometryReader { proxy in
                                VStack {
                                    Spacer(minLength: 0)
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(color(day))
                                        .frame(height: max(6, proxy.size.height * day.hours / top))
                                }
                            }
                            Text(day.label)
                                .font(Theme.Typeface.caption.weight(day.isToday ? .bold : .regular))
                                .foregroundStyle(day.isToday ? Theme.ink : Theme.muted)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(day.label): \(Int(day.hours.rounded())) hours\(day.reached ? ", goal reached" : "")")
                    }
                }
                .frame(height: Theme.Size.chart)
                .animation(Motion.value, value: days.map(\.hours))
                HStack(spacing: Theme.Spacing.md) {
                    LegendDot(color: Theme.success, title: "Goal reached")
                    LegendDot(color: Theme.apricot, title: "Not reached")
                    LegendDot(color: Theme.accent, title: "In progress")
                }
            }
            .card(padding: Theme.Spacing.lg)
        }
    }

    private func color(_ day: DayHours) -> Color {
        if day.hours == 0 { return Theme.track }
        if day.reached { return Theme.success }
        return day.isRunning ? Theme.accent : Theme.apricot
    }
}
