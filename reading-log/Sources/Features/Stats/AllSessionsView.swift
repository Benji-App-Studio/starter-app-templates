import SwiftData
import SwiftUI

/// "Reading sessions": every session, newest day first. Swipe a session to delete it.
struct AllSessionsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ReadingSession.date, order: .reverse) private var sessions: [ReadingSession]
    @State private var removals = 0

    private var days: [(date: Date, sessions: [ReadingSession])] {
        let grouped = Dictionary(grouping: sessions) { Calendar.current.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }

    var body: some View {
        List {
            ForEach(days, id: \.date) { day in
                Section(day.date.formatted(date: .abbreviated, time: .omitted)) {
                    ForEach(day.sessions) { session in
                        SessionRow(session: session)
                            .listRowBackground(Theme.surface)
                            .swipeActions {
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    session.book?.sessions.removeAll { $0.persistentModelID == session.persistentModelID }
                                    context.delete(session)
                                    removals += 1
                                }
                            }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .overlay {
            if sessions.isEmpty {
                ContentUnavailableView("No sessions yet", systemImage: "timer",
                                       description: Text("Start a reading session from a book in My Books."))
            }
        }
        .navigationTitle("Reading sessions")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.warning, trigger: removals)
    }
}
