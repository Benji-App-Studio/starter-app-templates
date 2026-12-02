import SwiftData
import SwiftUI

/// The year in pixels, then that year's days as journal entries, newest first. A day removed from
/// its sheet leaves an Undo line above the tab bar for a few seconds.
struct JournalView: View {
    @Binding var tab: AppTab

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CheckIn.day, order: .reverse) private var checkIns: [CheckIn]
    @State private var year = DayKey.year(of: DayKey.today)
    @State private var openDay: DayRoute?
    @State private var removed: CheckInSnapshot?
    @State private var saves = 0
    @State private var notice: Notice?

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
                                .accessibilityHint("Opens this day")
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
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let removed {
                UndoRemoveBar(day: removed.day) { undo(removed) }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xs)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: Motion.rise)))
            }
        }
        .animation(Motion.step, value: removed)
        .sheet(item: $openDay) { route in
            DaySheet(route: route, onSaved: { saves += 1 }, onRemoved: remember)
        }
        .task(id: removed?.id) { await expireUndo() }
        .sensoryFeedback(.success, trigger: saves)
        .noticeAlert($notice)
    }

    private func remember(_ snapshot: CheckInSnapshot) {
        removed = snapshot
        AccessibilityNotification.Announcement("Removed \(DayKey.relative(snapshot.day)). Undo is available.").post()
    }

    private func undo(_ snapshot: CheckInSnapshot) {
        removed = nil
        do {
            try context.restore(snapshot)
            saves += 1
        } catch {
            notice = Notice(title: "Could not put the day back", message: "The day was not restored. Add it again from the year above; nothing else changed.")
        }
    }

    /// Undo is offered for a short while, then the line fades away.
    private func expireUndo() async {
        guard removed != nil else { return }
        try? await Task.sleep(for: Motion.undoWindow)
        guard !Task.isCancelled else { return }
        removed = nil
    }
}
