import SwiftUI

/// One slice of the discount wheel.
struct WheelSegment: Identifiable {
    let id: Int
    /// "5%", or nil for the gift slice.
    let label: String?

    /// Clockwise from the top at rest, as on the reference wheel.
    static let all: [WheelSegment] = ["5%", nil, "5%", "15%", "5%", "25%", "5%", "10%"]
        .enumerated().map { WheelSegment(id: $0.offset, label: $0.element) }

    static let tenPercent = 7
    static let gift = 1
}
