import Foundation

/// Everything the painters need to know about one moment.
struct CandleFrame {
    /// Seconds, for everything that moves by itself. Stands still with Reduce Motion.
    let time: TimeInterval
    let now: Date
    let hours: Double
    let left: Double
    let flame: Double
    let gust: Double
    let candlelight: Double
    let dusk: Double
    let plate: Double
    let lid: Double
    let aside: Double
    let match: Double
    let thickness: Double
    let pressed: Double
    let pot: Double
    let panel: Double
    /// 0 above the wax, 1 down in it.
    let dip: Double
    let smokeAge: Double?
    let smokeFrom: Double
    let cut: (age: Double, hours: Double)?
    /// When the candle is out, or would be if it was lit at the planned time or now.
    let end: Date
    let isLit: Bool
    let finger: CGPoint?

    init(_ candle: Candle, at now: Date) {
        self.now = now
        time = candle.isMoving ? now.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000) : 0
        hours = candle.hours.value(at: now)
        left = candle.left(at: now)
        flame = max(0, candle.flame.value(at: now))
        gust = candle.gust.value(at: now)
        candlelight = candle.candlelight.value(at: now)
        dusk = candle.dusk.value(at: now)
        plate = candle.plate.value(at: now)
        lid = candle.lid.value(at: now)
        aside = candle.aside.value(at: now)
        match = candle.match.value(at: now)
        thickness = candle.thickness.value(at: now)
        pressed = candle.pressed.value(at: now)
        pot = candle.pot.value(at: now)
        panel = candle.panel.value(at: now)
        dip = Self.dip(since: candle.dipAt, now: now)
        smokeAge = candle.smokeAt.map { now.timeIntervalSince($0) }.flatMap { $0 >= 0 && $0 < 5.5 ? $0 : nil }
        smokeFrom = candle.smokeFrom
        cut = candle.cutPiece.map { (now.timeIntervalSince($0.date), $0.hours) }.flatMap { $0.0 < 0.9 ? $0 : nil }
        isLit = candle.startedAt != nil
        end = (candle.startedAt ?? candle.plannedStart ?? now).addingTimeInterval(hours.rounded() * 3600)
        finger = candle.finger
    }

    /// Down in half a second, a short rest in the wax, and slowly up.
    private static func dip(since start: Date?, now: Date) -> Double {
        guard let start else { return 0 }
        let t = now.timeIntervalSince(start)
        switch t {
        case ..<0: return 0
        case ..<0.45: return smooth(t / 0.45)
        case ..<0.75: return 1
        case ..<1.5: return 1 - smooth((t - 0.75) / 0.75)
        default: return 0
        }
    }

    private static func smooth(_ t: Double) -> Double { t * t * (3 - 2 * t) }
}
