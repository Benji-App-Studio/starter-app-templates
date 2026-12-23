import Foundation

/// The amount behind the thin bar on an expanded card row: time for timed kinds, volume for bottles.
/// Bars in one card are drawn against the largest value of the same measure.
struct EntryMeasure {
    enum Scale { case time, volume }

    let scale: Scale
    let amount: Double
    let label: String

    static func make(_ entry: LogEntry, unit: VolumeUnit, now: Date = .now) -> EntryMeasure? {
        switch entry.kind {
        case .bottle, .hydration:
            return entry.amountML.map { EntryMeasure(scale: .volume, amount: $0, label: unit.format($0)) }
        case .combo where entry.subtype == "bottle":
            return entry.amountML.map { EntryMeasure(scale: .volume, amount: $0, label: unit.format($0)) }
        case .pump:
            if let total = EntrySummary.pumpTotal(entry) {
                return EntryMeasure(scale: .volume, amount: total, label: unit.format(total))
            }
            return time(entry.duration(at: now))
        case .breastfeed, .combo, .sleep, .parentSleep:
            return time(entry.duration(at: now))
        default:
            return nil
        }
    }

    private static func time(_ seconds: TimeInterval) -> EntryMeasure? {
        seconds > 0 ? EntryMeasure(scale: .time, amount: seconds, label: Format.duration(seconds, showSeconds: seconds < 600)) : nil
    }
}
