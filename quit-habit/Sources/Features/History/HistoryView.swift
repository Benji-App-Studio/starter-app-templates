import SwiftData
import SwiftUI

/// Every attempt so far, the week's cravings, and the totals across all of them.
struct HistoryView: View {
    @Query(sort: \Attempt.startedAt, order: .reverse) private var attempts: [Attempt]
    @Query(sort: \Craving.createdAt, order: .reverse) private var cravings: [Craving]

    var body: some View {
        NavigationStack {
            Group {
                if attempts.isEmpty {
                    EmptyTrail(
                        title: "Nothing to look back on yet",
                        message: "Your attempts, the cravings you get through and the totals across all of them will collect here."
                    )
                } else {
                    TimelineView(.everyMinute) { context in
                        HistoryContent(attempts: attempts, cravings: cravings, now: context.date)
                    }
                }
            }
            .background(Theme.background)
            .navigationTitle("History")
        }
    }
}
