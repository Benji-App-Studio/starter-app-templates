import SwiftData
import SwiftUI

/// The year in pixels, then that year's days as journal entries, newest first.
struct JournalView: View {
    @Binding var tab: AppTab

    @Query(sort: \CheckIn.day, order: .reverse) private var checkIns: [CheckIn]
    @State private var year = DayKey.year(of: DayKey.today)
    @State private var openDay: DayRoute?

    var body: some View {
        let today = DayKey.today
        let currentYear = DayKey.year(of: today)
        let prefix = "\(year)-"
        let entries = checkIns.filter { $0.day.hasPrefix(prefix) }
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                PageHeader(overline: "\(entries.count) \(entries.count == 1 ? "day" : "days") in \(String(year))", title: "Journal") {
                    YearSwitcher(year: $year, currentYear: currentYear)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    YearPixels(
                        year: year,
                        moods: Dictionary(entries.map { ($0.day, $0.mood) }, uniquingKeysWith: { first, _ in first }),
                        today: today,
                        onSelect: { openDay = DayRoute(day: $0) }
                    )
                    MoodLegend()
                }

                if entries.isEmpty {
                    JournalEmptyState(year: year, isCurrentYear: year == currentYear) { tab = .today }
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        SectionLabel(title: "Entries")
                        LazyVStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            ForEach(entries) { entry in
                                Button { openDay = DayRoute(day: entry.day) } label: {
                                    EntryRow(checkIn: entry)
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.page)
        }
        .background(Theme.paper)
        .sheet(item: $openDay, content: DaySheet.init)
    }
}
