import SwiftUI

/// The part of a picture under the filter, measured from the right edge.
struct FilterArea: Shape {
    var covered: Double

    nonisolated var animatableData: Double {
        get { covered }
        set { covered = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        let width = rect.width * covered
        return Path(CGRect(x: rect.maxX - width, y: rect.minY, width: width, height: rect.height))
    }
}
