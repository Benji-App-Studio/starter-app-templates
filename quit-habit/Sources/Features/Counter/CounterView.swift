import SwiftData
import SwiftUI

/// Home: the live counter, what it has kept, the next milestone, and the craving card.
struct CounterView: View {
    @Query(filter: #Predicate<Attempt> { $0.endedAt == nil }, sort: \Attempt.startedAt, order: .reverse)
    private var current: [Attempt]

    var body: some View {
        if let attempt = current.first {
            CounterContent(attempt: attempt)
        } else {
            EmptyTrail(
                title: "Ready when you are",
                message: "The counter starts the moment you say so. Every hour after that adds to your time and your money."
            )
        }
    }
}
