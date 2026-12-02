import SwiftUI

/// The title, the three numbers, the week chart and every fast, newest first: the running fast
/// on top, the finished ones, then the open slot to log a past fast. With nothing saved the screen
/// keeps this shape: dashes in the numbers, the chart frame with its goal line, and the open slot.
struct HistoryList: View {
    /// Finished fasts, newest first.
    let fasts: [Fast]
    let active: Fast?
    let goalHours: Int
    let now: Date
    let onSelect: (Fast) -> Void
    let onLog: () -> Void

    private func subtitle(_ totals: Totals) -> String {
        if totals.count == 0 {
            return active == nil ? "Nothing saved yet" : "Your first fast is running"
        }
        let hours = Int(totals.totalHours.rounded())
        return "\(totals.count) \(totals.count == 1 ? "fast" : "fasts"), \(hours) hours in all"
    }

    private var slotDetail: String {
        if !fasts.isEmpty { return "Fasts from before the app count too" }
        return active == nil
            ? "Fasts land here when you end them, or add one you already did"
            : "This one lands here when you end it, or add one you already did"
    }

    var body: some View {
        let totals = Totals(fasts: fasts, now: now)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                SheetTitle(title: "History", subtitle: subtitle(totals))
                HistoryStats(streaks: Streaks(fasts: fasts, now: now), totals: totals)
                WeekChart(
                    days: DayHours.week(fasts: fasts, active: active, now: now),
                    goalHours: goalHours,
                    averageHours: totals.averageHours
                )
                // The bars and labels sit in fixed bands; VoiceOver reads the whole week instead.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)

                LazyVStack(alignment: .leading, spacing: 0) {
                    SectionTitle(title: "All fasts")
                        .padding(.bottom, Theme.Spacing.xs)
                    if let active {
                        Button { onSelect(active) } label: {
                            RunningFastRow(fast: active, now: now)
                        }
                        .buttonStyle(PressStyle())
                        Hairline()
                    }
                    ForEach(fasts) { fast in
                        Button { onSelect(fast) } label: {
                            FastRow(fast: fast, now: now)
                        }
                        .buttonStyle(PressStyle())
                        Hairline()
                    }
                    AddFastRow(detail: slotDetail, action: onLog)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollIndicators(.hidden)
    }
}
