import SwiftData
import SwiftUI

/// "Sessions" for one book: the averages, then every session. The per-session pace columns are
/// part of PRO; free readers see pages and time. Swipe a session to delete it.
struct BookSessionsView: View {
    let book: Book
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var removals = 0

    private var sessions: [ReadingSession] { book.liveSessions.sorted { $0.date > $1.date } }
    private var timed: [ReadingSession] { sessions.filter { $0.seconds >= 60 && $0.pages > 0 } }

    private var averagePages: Int { sessions.isEmpty ? 0 : book.totalPagesRead / sessions.count }
    private var averageSeconds: Int { sessions.isEmpty ? 0 : book.totalSeconds / sessions.count }
    private var minutesPerPage: Double? {
        let pages = timed.reduce(0) { $0 + $1.pages }
        guard pages > 0 else { return nil }
        return Double(timed.reduce(0) { $0 + $1.seconds }) / 60 / Double(pages)
    }

    var body: some View {
        List {
            Section {
                Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                    GridRow {
                        StatTile(symbol: "book.pages", label: "Av. pages read", value: "\(averagePages)")
                        StatTile(symbol: "clock", label: "Av. read time", value: ReadingFormat.hoursMinutes(averageSeconds))
                    }
                    GridRow {
                        StatTile(symbol: "timer", label: "Av. min/page", value: ReadingFormat.decimal(minutesPerPage))
                        StatTile(symbol: "speedometer", label: "Av. pages/h", value: ReadingFormat.decimal(book.pagesPerHour))
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Theme.clear)
            } header: {
                Text("Average stats")
            }

            Section {
                ForEach(sessions) { session in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(session.date.formatted(date: .abbreviated, time: .shortened))
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        HStack(spacing: Theme.Spacing.md) {
                            metric("Pages read", "\(session.pages)")
                            metric("Read time", ReadingFormat.full(session.seconds))
                        }
                        if model.entitled {
                            HStack(spacing: Theme.Spacing.md) {
                                metric("Min / page", ReadingFormat.decimal(session.minutesPerPage))
                                metric("Pages / h", ReadingFormat.decimal(session.pagesPerHour))
                            }
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                    .listRowBackground(Theme.surface)
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            book.sessions.removeAll { $0.persistentModelID == session.persistentModelID }
                            context.delete(session)
                            removals += 1
                        }
                    }
                }
            } header: {
                Text("All sessions")
            }

            if !model.entitled {
                Section {
                    HStack(spacing: Theme.Spacing.sm) {
                        QuillAvatar(size: Theme.Size.tinyAvatar)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("Best session?")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text("See your detailed stats for every reading session.")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        Spacer(minLength: Theme.Spacing.xs)
                        GetProPill { model.presentPaywall() }
                    }
                    .listRowBackground(Theme.goldSoft)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .overlay {
            if sessions.isEmpty {
                ContentUnavailableView("No sessions yet", systemImage: "timer",
                                       description: Text("Sessions for this book appear here once you stop the timer."))
            }
        }
        .navigationTitle("Sessions")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.warning, trigger: removals)
    }

    private func metric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label.uppercased())
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.callout.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
