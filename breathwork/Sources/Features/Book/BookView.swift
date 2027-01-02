import SwiftData
import SwiftUI

/// The book: one page for each week, a hole for each session, and a bar that plays them.
struct BookView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \BreathSession.date, order: .reverse) private var sessions: [BreathSession]
    @State private var music = BookMusic()
    @State private var opened: BookWeek?
    @State private var place = ScrollPosition(edge: .top)

    var body: some View {
        let stats = Stats(sessions: sessions)
        let pages = BookWeek.pages(of: sessions, now: model.today)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Your book").font(Theme.Typeface.display).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                    Text(summary(stats))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .padding(.top, Theme.Spacing.xs)
                page(pages[0], title: "This week")
                LongestBreathCard()
                if pages.count > 1 {
                    Text("Earlier weeks").font(Theme.Typeface.title3).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                    ForEach(pages.dropFirst()) { week in page(week, title: title(week)) }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollPosition($place)
        .scrollIndicators(.hidden)
        .background(Theme.page)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .sheet(item: $opened) { WeekSheet(week: $0, title: $0 == pages[0] ? "This week" : title($0)) }
        .onChange(of: model.tab) { _, tab in if tab != .book { music.stop() } }
        .onChange(of: model.justPunched) { _, hole in if hole != nil { place.scrollTo(edge: .top) } }
        .onChange(of: scenePhase) { _, phase in if phase != .active { music.stop() } }
        .onDisappear { music.stop() }
    }

    private func page(_ week: BookWeek, title: String) -> some View {
        WeekPage(week: week, title: title, music: music) { opened = week }
    }

    private func summary(_ stats: Stats) -> String {
        guard !stats.sessions.isEmpty else { return "Each session makes a hole. Play it, and you hear your week." }
        let streak = stats.streak(today: model.today)
        let all = "\(Formats.count(stats.breaths, "breath", "breaths")) in \(Formats.count(stats.minutes, "minute", "minutes"))."
        return streak == 0 ? all : "\(Formats.count(streak, "day", "days")) in a row. \(all)"
    }

    private func title(_ week: BookWeek) -> String {
        (week.start..<(week.days.last ?? week.start)).formatted(.interval.month(.abbreviated).day())
    }
}
