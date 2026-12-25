import SwiftData
import SwiftUI

/// The Diary tab: everything logged, grouped by day and newest first, down to the day you joined.
/// Chips narrow it to one kind of entry; a card opens the entry in full.
struct DiaryView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var checkIns: [CheckIn]
    @Query private var cravings: [CravingLog]
    @Query private var slips: [Slip]
    @Query private var memories: [Memory]
    @Query private var challenges: [Challenge]
    @Query private var trophies: [TrophyUnlock]
    @Query private var breaths: [BreathSession]
    @Query private var posts: [CirclePost]
    @State private var filter: DiaryKind?

    var body: some View {
        let all = entries
        let counts = Dictionary(grouping: all, by: \.kind).mapValues(\.count)
        let kinds = DiaryKind.allCases.filter { counts[$0] != nil }
        // A filter whose last entry was deleted (a post, for example) falls back to everything.
        let shownKind = filter.flatMap { counts[$0] == nil ? nil : $0 }
        let days = DiaryFeed.days(shownKind.map { kind in all.filter { $0.kind == kind } } ?? all)
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    Masthead(title: "Diary", subtitle: subtitle(for: all, shown: shownKind.flatMap { counts[$0] }))
                        .padding(.horizontal, Theme.Spacing.gutter)
                    if kinds.count > 1 {
                        DiaryFilterBar(kinds: kinds, counts: counts, total: all.count, selection: $filter)
                            .padding(.top, Theme.Spacing.sm)
                    }
                    if !all.contains(where: \.kind.isPersonal) {
                        DiaryStartCard(onCheckIn: openCheckIn, onMemory: openMemory)
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.top, Theme.Spacing.md)
                    }
                    ForEach(days) { day in
                        DiaryDayHeader(title: DiaryFeed.title(for: day.day), count: day.entries.count,
                                       showsRail: day.id != days.first?.id)
                        ForEach(day.entries) { entry in
                            row(entry, isFirst: entry.id == days.first?.entries.first?.id,
                                isLast: entry.id == days.last?.entries.last?.id)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.reduced(Motion.quick, reduceMotion: reduceMotion), value: filter)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DiaryEntry.self) { entry in
                DiaryDetailView(entry: entry)
            }
        }
    }

    @ViewBuilder private func row(_ entry: DiaryEntry, isFirst: Bool, isLast: Bool) -> some View {
        let row = DiaryRow(entry: entry, railAbove: !isFirst, railBelow: !isLast)
        if entry.opensDetail {
            NavigationLink(value: entry) { row }
                .buttonStyle(PressStyle())
        } else {
            row
        }
    }

    private var entries: [DiaryEntry] {
        DiaryFeed.entries(checkIns: checkIns, cravings: cravings, slips: slips, memories: memories,
                          challenges: challenges, trophies: trophies, breaths: breaths, posts: posts,
                          joinedAt: model.profile.joinedAt, currencyCode: model.profile.currencyCode)
    }

    /// `shown` is the number of entries behind the chosen chip, nil when the chip is "All".
    private func subtitle(for all: [DiaryEntry], shown: Int?) -> String {
        guard all.count > 1, let first = all.last else { return "Everything you log, in one place." }
        if let shown { return "\(shown) of \(all.count) entries" }
        let since = first.date.formatted(.dateTime.day().month(.wide))
        return "\(all.count) entries since \(since)"
    }

    private func openCheckIn() {
        router.open(.checkIn)
    }

    private func openMemory() {
        router.open(.memory)
    }
}
