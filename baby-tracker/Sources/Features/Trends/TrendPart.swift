import SwiftUI

/// One colored share of a trend value, like "Bottle Feed 1" under Feed Sessions or "Left 9m 20s".
struct TrendPart: Identifiable {
    let title: String
    let color: Color
    let value: Double

    var id: String { title }
}
