nonisolated struct Challenge: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let days: Int
    let rule: ChallengeRule

    var target: Int {
        switch rule {
        case .everyDay(let steps): steps * days
        case .total(let steps): steps
        }
    }
}
