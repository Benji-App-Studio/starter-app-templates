import Foundation

/// A quick answer to "When did you stop?".
struct StartPick: Identifiable {
    let daysAgo: Int
    let label: String

    var id: Int { daysAgo }

    static let all: [StartPick] = [
        StartPick(daysAgo: 0, label: "Just now"),
        StartPick(daysAgo: 1, label: "Yesterday"),
        StartPick(daysAgo: 3, label: "3 days ago"),
        StartPick(daysAgo: 7, label: "A week ago"),
    ]
}
