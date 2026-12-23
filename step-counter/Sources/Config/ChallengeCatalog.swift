/// Personal challenges. They run on this phone only; there is no leaderboard or server.
nonisolated enum ChallengeCatalog {
    static let all: [Challenge] = [
        Challenge(id: "week10k", title: "10K week", detail: "Walk 10,000 steps on each of the next 7 days.",
                  symbol: "calendar", days: 7, rule: .everyDay(10_000)),
        Challenge(id: "fifty5", title: "50K in 5", detail: "Collect 50,000 steps in 5 days, any way you like.",
                  symbol: "bolt", days: 5, rule: .total(50_000)),
        Challenge(id: "weekend", title: "Weekend wander", detail: "12,000 steps on both days of a weekend.",
                  symbol: "sun.max", days: 2, rule: .everyDay(12_000)),
        Challenge(id: "month300", title: "300K month", detail: "300,000 steps in 30 days. About 10,000 a day.",
                  symbol: "mountain.2", days: 30, rule: .total(300_000)),
        Challenge(id: "streak14", title: "Two-week habit", detail: "6,000 steps every day for 14 days.",
                  symbol: "flame", days: 14, rule: .everyDay(6_000)),
    ]

    static func challenge(id: String) -> Challenge? {
        all.first { $0.id == id }
    }
}
