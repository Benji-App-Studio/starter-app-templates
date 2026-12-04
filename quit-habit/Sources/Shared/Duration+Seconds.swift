import Foundation

extension Duration {
    /// Whole and fractional seconds, for APIs that still take a TimeInterval.
    nonisolated var timeInterval: TimeInterval {
        let parts = components
        return TimeInterval(parts.seconds) + TimeInterval(parts.attoseconds) / 1e18
    }
}
