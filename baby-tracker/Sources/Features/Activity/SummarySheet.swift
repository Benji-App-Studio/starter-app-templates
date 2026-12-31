import SwiftData
import SwiftUI

/// The profile's day at a glance: a row per kind with its count and totals, for today or the last 24 hours.
struct SummarySheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Query private var entries: [LogEntry]
    @State private var range = SummaryRange.today

    init(profileID: UUID) {
        // Three days hold every sleep that can reach into the last 24 hours.
        let since = Date.now.addingTimeInterval(-3 * 86_400)
        _entries = Query(filter: #Predicate { $0.profileID == profileID && $0.start >= since })
    }

    var body: some View {
        let span = range.span(today: model.today)
        let totals = DayStats.summary(DayStats.within(span, entries), in: span, units: model.units)
        VStack(spacing: 0) {
            SheetHeader(title: "Summary", symbol: "xmark", label: "Close", action: { dismiss() }) { EmptyView() }
            SegmentedPicker(options: [SummaryRange.today, .last24Hours].map { ($0, $0.title) }, selection: $range)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            ScrollView {
                if totals.isEmpty {
                    EmptyNote(icon: "icon-summary", title: "Nothing logged yet",
                              message: range == .today ? "What you log today adds up here." : "The last 24 hours add up here.")
                } else {
                    DayTotals(totals: totals)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.section)
                }
            }
            .animation(Motion.card, value: range)
        }
        .background(Theme.background)
    }
}
