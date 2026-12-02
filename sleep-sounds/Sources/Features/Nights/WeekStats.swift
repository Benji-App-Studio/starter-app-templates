import Foundation

/// The three numbers above the chart, computed the way the original template did.
struct WeekStats: Equatable {
    /// Nights with any listening in the last seven.
    let nights: Int
    /// Average minutes on those nights, 0 when there were none.
    let averageMinutes: Int
    /// Share of rated nights that were "rested", nil when nothing is rated.
    let restedPercent: Int?

    init(bars: [NightBar], sessions: [NightSession]) {
        let listened = bars.filter { $0.minutes > 0 }
        nights = listened.count
        let total = listened.reduce(0) { $0 + $1.minutes }
        averageMinutes = nights > 0 ? Int((Double(total) / Double(nights)).rounded()) : 0
        let rated = sessions.filter { $0.rating != nil }
        let rested = rated.filter { $0.rating == .rested }.count
        restedPercent = rated.isEmpty ? nil : Int((Double(rested) / Double(rated.count) * 100).rounded())
    }
}
