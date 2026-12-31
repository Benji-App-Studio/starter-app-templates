import SwiftUI

extension VerticalAlignment {
    private struct UpperQuarter: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat { context.height / 4 }
    }

    /// Keeps the upper part of a tall photo in a low frame, where the faces are, whatever the two heights.
    static let upperQuarter = VerticalAlignment(UpperQuarter.self)
}
