import Foundation

/// One night in the week: the minutes listened and when, for the chart and the week's figures.
struct NightBar: Identifiable, Hashable {
    let night: Date
    let minutes: Int
    let isTonight: Bool
    /// Every stretch that played that night, earliest first.
    let windows: [NightWindow]

    var id: Date { night }
}
