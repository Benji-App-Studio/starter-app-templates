import Foundation

/// One night's bar in the week chart.
struct NightBar: Identifiable, Hashable {
    let night: Date
    let minutes: Int
    let isTonight: Bool

    var id: Date { night }
}
