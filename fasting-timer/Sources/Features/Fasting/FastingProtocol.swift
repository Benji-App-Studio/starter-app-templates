import Foundation

/// A length of the candle. The id is stored with every fast: "16:8" is 16 hours of fasting and 8 hours of eating.
struct FastingProtocol: Identifiable, Hashable, Sendable {
    let id: String
    let fastHours: Int
    /// One line a person would say about it.
    let note: String
    /// Long candles are part of Pro.
    var isPro = false

    var eatHours: Int { 24 - fastHours }

    /// The lengths on offer, shortest first. Edit the words freely; never change an id.
    static let all: [FastingProtocol] = [
        FastingProtocol(id: "12:12", fastHours: 12, note: "Dinner to breakfast. A gentle first week."),
        FastingProtocol(id: "13:11", fastHours: 13, note: "One more hour of evening."),
        FastingProtocol(id: "14:10", fastHours: 14, note: "A later breakfast, nothing after dinner."),
        FastingProtocol(id: "16:8", fastHours: 16, note: "Lunch to dinner. The one most people know."),
        FastingProtocol(id: "17:7", fastHours: 17, note: "A late lunch and dinner."),
        FastingProtocol(id: "18:6", fastHours: 18, note: "Two meals in six hours."),
        FastingProtocol(id: "20:4", fastHours: 20, note: "One big meal and a snack.", isPro: true),
        FastingProtocol(id: "21:3", fastHours: 21, note: "Three hours to eat.", isPro: true),
        FastingProtocol(id: "22:2", fastHours: 22, note: "Two hours to eat.", isPro: true),
        FastingProtocol(id: "23:1", fastHours: 23, note: "One meal a day.", isPro: true),
    ]

    static let defaultID = "16:8"

    static func with(id: String) -> FastingProtocol {
        all.first { $0.id == id } ?? all[3]
    }

    static func isKnown(_ id: String) -> Bool {
        all.contains { $0.id == id }
    }

    /// The first candle. It is a small step from what someone does already: `gap` is their hours without food today.
    static func suggestion(gap: Double, experience: String?, limit: Int) -> FastingProtocol {
        let hours = switch experience {
        case "likes": min(18, max(16, gap))
        case "notForMe": min(14, max(12, gap))
        default: min(14, max(12, gap + 1))
        }
        return nearest(to: hours, upTo: min(18, limit))
    }

    /// The offered length that is nearest to `hours`.
    static func nearest(to hours: Double, upTo limit: Int = 23) -> FastingProtocol {
        all.filter { $0.fastHours <= limit }.min { abs(Double($0.fastHours) - hours) < abs(Double($1.fastHours) - hours) } ?? all[0]
    }
}
