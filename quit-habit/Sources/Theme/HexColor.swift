import Foundation

/// Arithmetic on 0xRRGGBB values, so tints worked out from the accent stay exact in both appearances.
enum HexColor {
    /// `base` moved `amount` (0 to 1) of the way towards `target`, channel by channel.
    static func mix(_ base: UInt32, towards target: UInt32, by amount: Double) -> UInt32 {
        let t = min(1, max(0, amount))
        func channel(_ shift: UInt32) -> UInt32 {
            let from = Double((base >> shift) & 0xFF)
            let to = Double((target >> shift) & 0xFF)
            return UInt32((from + (to - from) * t).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }
}
