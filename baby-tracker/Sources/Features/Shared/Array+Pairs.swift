import Foundation

extension Array {
    /// Two by two; an odd last one stands alone.
    var pairs: [[Element]] {
        stride(from: 0, to: count, by: 2).map { Array(self[$0..<Swift.min($0 + 2, count)]) }
    }
}
