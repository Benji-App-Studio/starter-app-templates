import SwiftData
import SwiftUI

/// The first tab: "<Name>'s Journal", today's prompt, the active challenge and every entry, newest first.
/// The flame opens My Streaks, the trophy opens Challenges, "Write Entry" opens the editor.
struct JournalView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    @State private var search = ""
    @State private var editing: JournalEntry?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(Theme.Typeface.subheadline.weight(.medium))
                        .foregroundStyle(Theme.secondary)
                    if search.isEmpty {
                        TodayPromptCard(prompt: todayPrompt) {
                            router.writeEntry(EntryDraft(prompt: todayPrompt))
                        }
                        ChallengeBanner()
                    }
                    if entries.isEmpty {
                        EmptyState(
                            art: "art-journal-empty",
                            title: "Your journal is waiting",
                            message: model.isNewToJournaling == false
                                ? "Pick up your practice here. Today's prompt is ready when you are."
                                : "Start with one line about something good today. Small things count."
                        )
                    } else {
                        SectionHeader(title: search.isEmpty ? "Entries" : "Results")
                            .padding(.top, Theme.Spacing.xs)
                        if filtered.isEmpty {
                            Text("No entries match \u{201C}\(search)\u{201D}.")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                        ForEach(filtered) { entry in
                            Button { editing = entry } label: {
                                EntryCard(entry: entry)
                            }
                            .buttonStyle(PressStyle(scale: 0.98))
                            .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, 96)
                .animation(Motion.list, value: entries.count)
            }
            .background(Backdrop())
            .overlay(alignment: .bottomTrailing) {
                FloatingButton(title: "Write Entry") { router.writeEntry() }
                    .padding(Theme.Spacing.gutter)
            }
            .searchable(text: $search, prompt: "Search entries")
            .tabHeader(model.journalTitle)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    NavigationLink(value: JournalRoute.streaks) {
                        Label {
                            Text("\(streaks.current)-day streak")
                        } icon: {
                            HStack(spacing: Theme.Spacing.xxs) {
                                Image(systemName: "flame.fill")
                                    .foregroundStyle(Theme.flame)
                                Text(streaks.current, format: .number)
                                    .font(Theme.Typeface.headline.monospacedDigit())
                                    .foregroundStyle(Theme.ink)
                                    .contentTransition(.numericText(value: Double(streaks.current)))
                            }
                        }
                        .labelStyle(.iconOnly)
                    }
                    .accessibilityLabel("My streaks, \(streaks.current) days")
                    NavigationLink(value: JournalRoute.challenges) {
                        Image(systemName: "trophy.fill")
                            .foregroundStyle(Theme.accent)
                    }
                    .accessibilityLabel("Challenges")
                }
            }
            .navigationDestination(for: JournalRoute.self) { route in
                switch route {
                case .streaks: StreaksView()
                case .challenges: ChallengesView()
                }
            }
            .sheet(item: $editing) { entry in
                EntryEditor(entry: entry)
            }
        }
    }

    private var todayPrompt: String {
        PromptPicker.today(for: model.focuses).text
    }

    private var streaks: Streaks {
        Streaks(dates: entries.map(\.date))
    }

    private var filtered: [JournalEntry] {
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return entries }
        return entries.filter {
            $0.text.localizedCaseInsensitiveContains(query) || $0.prompt.localizedCaseInsensitiveContains(query)
        }
    }
}
