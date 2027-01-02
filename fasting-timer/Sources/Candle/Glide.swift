import Foundation

/// A number on its way to another one. The scene asks for its value at the time of every frame.
struct Glide {
    enum Curve {
        /// Starts and ends softly.
        case smooth
        /// Fast at first, soft at the end.
        case out
        /// Slow at first, like something that falls.
        case fall
        /// A little past the end, and back.
        case settle
    }

    private var from: Double
    private(set) var to: Double
    private var start = Date.distantPast
    private var duration = 0.0
    private var curve = Curve.smooth

    init(_ value: Double) {
        from = value
        to = value
    }

    func value(at date: Date) -> Double {
        let passed = date.timeIntervalSince(start)
        guard duration > 0, passed < duration else { return to }
        guard passed > 0 else { return from }
        let t = passed / duration
        let eased = switch curve {
        case .smooth: t * t * (3 - 2 * t)
        case .out: 1 - pow(1 - t, 3)
        case .fall: t * t
        case .settle: 1 - exp(-6 * t) * cos(9 * t) * (1 - t)
        }
        return from + (to - from) * eased
    }

    mutating func go(to target: Double, in seconds: Double, after delay: Double = 0, curve: Curve = .smooth, now: Date = .now) {
        from = value(at: now)
        to = target
        start = now.addingTimeInterval(delay)
        duration = seconds
        self.curve = curve
    }

    mutating func jump(to value: Double) { self = Glide(value) }
}
