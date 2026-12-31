import SwiftUI

/// The bright edge of the filter glass. At 0 and 1 the glass is off the picture, so nothing is drawn.
struct FilterEdge: Shape {
    var covered: Double

    nonisolated var animatableData: Double {
        get { covered }
        set { covered = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        guard covered > 0.001, covered < 0.999 else { return Path() }
        return Path(CGRect(x: rect.maxX - rect.width * covered - 1, y: rect.minY, width: 2, height: rect.height))
    }
}
