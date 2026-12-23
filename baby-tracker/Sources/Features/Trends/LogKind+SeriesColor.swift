import SwiftUI

extension LogKind {
    /// Bar and legend color in History and Trends. Feed kinds get their own colors so a day's
    /// breastfeeds, bottles and solids read apart; everything else uses the kind's bar color.
    var seriesColor: Color {
        switch self {
        case .bottle: Theme.apricot
        case .solids: Theme.destructive
        case .combo: LogKind.routine.barColor
        default: barColor
        }
    }
}
