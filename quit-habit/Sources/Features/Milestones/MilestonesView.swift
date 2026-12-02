import SwiftData
import SwiftUI

/// Ten markers on a trail that fills as the current run goes on.
struct MilestonesView: View {
    @Query(filter: #Predicate<Attempt> { $0.endedAt == nil }, sort: \Attempt.startedAt, order: .reverse)
    private var current: [Attempt]

    /// The trail only changes on the scale of minutes, so it refreshes twice a minute.
    private static let refresh: TimeInterval = 30

    var body: some View {
        NavigationStack {
            Group {
                if let attempt = current.first(where: \.isLive) {
                    TimelineView(.periodic(from: .now, by: Self.refresh)) { context in
                        MilestonesContent(startedAt: attempt.startedAt, now: context.date)
                    }
                } else {
                    EmptyTrail(
                        title: "Ten markers along the way",
                        message: "From the first 12 hours to a full year. They fill in on their own once the counter runs."
                    )
                }
            }
            .background(Theme.background)
            .navigationTitle("Milestones")
        }
    }
}
