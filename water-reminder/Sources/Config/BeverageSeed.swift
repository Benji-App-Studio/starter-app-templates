import Foundation

/// One drink in the starting catalogue. Copied into SwiftData on first launch (`BeverageLibrary`),
/// where the person can resize, reorder, hide or edit it.
struct BeverageSeed: Sendable {
    let id: String
    let name: String
    let sizeMl: Int
    /// Share of the amount that counts towards the goal, in percent.
    let hydration: Int
    var caffeineMg = 0
    var sugary = false
    var alcohol = false
    let cup: CupStyle
    /// 0xRRGGBB.
    let color: UInt32
    var enabled = false
    /// Free drinks work without a subscription; the rest unlock with Pro.
    var free = false
}
