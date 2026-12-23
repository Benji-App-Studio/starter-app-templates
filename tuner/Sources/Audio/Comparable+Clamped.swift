import Foundation

extension Comparable {
    /// The value held inside `range`: the tempo slider, tap tempo and nudges use it.
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
