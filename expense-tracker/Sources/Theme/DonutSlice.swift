import SwiftUI

/// One share of the hatched donut.
struct DonutSlice: Identifiable {
    let id: UUID
    let value: Double
    let color: Color
}
