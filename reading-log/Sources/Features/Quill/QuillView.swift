import SwiftData
import SwiftUI

/// Quill's page. The reference has an AI assistant here; this app has no AI and no server, so
/// Quill reads the reader's own numbers instead: a greeting and the level, last week's report,
/// suggestions worked out from the goals, a word of the day from the saved words, and the quotes.
struct QuillView: View {
    @Environment(AppModel.self) private var model
    @Query private var sessions: [ReadingSession]
    @Query private var books: [Book]
    @State private var path = NavigationPath()
    @State private var showsRange = false

    private var stats: ReadingStats { ReadingStats(sessions: sessions, frozenDays: model.frozenDays) }

    private var words: [BookNote] {
        books.flatMap { $0.notes(of: .word) }.sorted { $0.createdAt < $1.createdAt }
    }

    private var quotes: [BookNote] {
        books.flatMap { $0.notes(of: .quote) }.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                        Mascot(pose: .reading, size: Theme.Size.smallArt, breathes: true)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text("Welcome back, \(model.greetingName)!")
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(Theme.ink)
                            Text(QuillConfig.todaysTip)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    LevelBar(stats: stats)

                    SectionLabel(title: "Reports")
                    ReportCard(
                        onOpen: { path.append(GoalsRoute.report(ReportRange.lastWeek)) },
                        onCustom: { showsRange = true }
                    )

                    SectionLabel(title: "Suggestions")
                    SuggestionCarousel(stats: stats, books: books)

                    SectionLabel(title: "Word of the day")
                    WordOfTheDay(words: words)

                    SectionLabel(title: "My quotes")
                    if quotes.isEmpty {
                        Text("Quotes you save while reading are collected here.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .card()
                    } else {
                        ForEach(quotes.prefix(5)) { quote in
                            QuoteCard(quote: quote)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(AppConfig.mascotName)
            .navigationDestination(for: GoalsRoute.self) { route in
                switch route {
                case .reminders: RemindersView()
                case let .report(range): ReportView(range: range)
                }
            }
            .sheet(isPresented: $showsRange) {
                DateRangeSheet { range in path.append(GoalsRoute.report(range)) }
            }
        }
    }
}
