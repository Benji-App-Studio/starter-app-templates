import SwiftUI

/// The chosen day: what it added up to, then every entry in order.
struct DayDetail: View {
    let day: Date
    let entries: [LogEntry]
    /// False when the profile has never saved anything, which gets a warmer first-run message.
    let hasHistory: Bool
    let open: (LogEntry) -> Void
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator

    var body: some View {
        if entries.isEmpty {
            empty
        } else {
            VStack(spacing: Theme.Spacing.xl) {
                DayTotals(totals: DayStats.summary(entries, in: DayStats.span(of: day), units: model.units))
                ListSection(title: "Timeline") {
                    ForEach(entries.sorted { $0.start > $1.start }) { entry in
                        TimelineRow(entry: entry) { open(entry) }
                    }
                }
            }
        }
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.lg) {
            EmptyNote(icon: "icon-summary",
                      title: hasHistory ? "Nothing logged on this day" : "Your days will gather here",
                      message: hasHistory ? "You can still add an entry and set its time to this day."
                                          : "Log a feed, nap or diaper on the Activity tab and it shows up here, day by day.")
            if !hasHistory {
                PrimaryButton(title: "Start logging") { navigator.tab = .activity }
                    .frame(maxWidth: 240)
            }
        }
    }
}
