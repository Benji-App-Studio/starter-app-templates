import Foundation

/// One stretch of listening placed on the night's clock, with the hues of what played.
nonisolated struct NightWindow: Hashable, Sendable {
    /// Hours after the midnight that begins the night's calendar day: 23.5 is 11:30 pm, 24.5 is
    /// 12:30 am the morning after.
    let start: Double
    let end: Double
    /// The mix's sound hues, in mix order.
    let hues: [UInt32]
}
