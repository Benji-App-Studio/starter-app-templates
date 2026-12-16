import Foundation

/// The big serif words on the right of a card's latest entry: "right" over "last side", "dirty", "120 mL".
struct CardStatement: Equatable {
    var value: String
    var unit: String?
    var caption: String?

    /// What the latest entry of a card says in one word or number, or nil when a word would say nothing.
    static func make(_ entry: LogEntry, unit volume: VolumeUnit, now: Date = .now) -> CardStatement? {
        switch entry.kind {
        case .breastfeed:
            if let side = entry.lastSide, side != .single { return CardStatement(value: side.title.lowercased(), caption: "last side") }
            return duration(entry.duration(at: now))
        case .combo:
            if entry.subtype == "bottle", let ml = entry.amountML { return amount(ml, volume) }
            if let side = entry.lastSide, side != .single { return CardStatement(value: side.title.lowercased(), caption: "last side") }
            return duration(entry.duration(at: now))
        case .bottle, .hydration:
            return entry.amountML.map { amount($0, volume) }
        case .pump:
            if let total = EntrySummary.pumpTotal(entry) { return amount(total, volume) }
            return duration(entry.duration(at: now))
        case .diaper:
            let kinds = entry.tags.compactMap(DiaperKind.init)
            if kinds.count > 1 { return CardStatement(value: "mixed", caption: kinds.map(\.rawValue).joined(separator: " + ")) }
            return kinds.first.map { CardStatement(value: $0.rawValue) }
        case .sleep, .parentSleep:
            return duration(entry.duration(at: now))
        case .mood:
            return entry.subtype.flatMap(Mood.init).map { CardStatement(value: $0.title.lowercased()) }
        case .solids, .nutrition:
            if let meal = entry.subtype.flatMap(Meal.init) { return CardStatement(value: meal.title.lowercased()) }
            let foods = entry.foods.map { $0.name.lowercased() }
            guard let first = foods.first else { return nil }
            return CardStatement(value: first, caption: foods.count > 1 ? "+ \(foods.count - 1) more" : nil)
        case .routine, .parentRoutine:
            return CardStatement(value: EntrySummary.title(entry).lowercased())
        default:
            return nil
        }
    }

    private static func amount(_ ml: Double, _ volume: VolumeUnit) -> CardStatement {
        let shown = volume.display(ml)
        let number = volume == .ml
            ? shown.formatted(.number.precision(.fractionLength(0)))
            : shown.formatted(.number.precision(.fractionLength(0...1)))
        return CardStatement(value: number, unit: volume.title)
    }

    private static func duration(_ seconds: TimeInterval) -> CardStatement? {
        seconds > 0 ? CardStatement(value: Format.duration(seconds, showSeconds: seconds < 600)) : nil
    }
}
