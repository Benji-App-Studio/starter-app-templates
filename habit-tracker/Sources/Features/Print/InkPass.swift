import Foundation

/// One roll over a sheet: which share of the ink goes on, and how far the roll has come.
nonisolated struct InkPass: Equatable, Sendable {
    /// The end of the share, in parts of the sheet (0 to 1).
    let upTo: Float
    /// Where the roll stands, in parts of the sheet's width; below 0 and above 1 it is off the paper.
    let front: Float

    /// How wide a fresh dot is drawn, or nil while the roll has not come over it. A dot is pulled
    /// long right behind the roll and settles to round a little later.
    func stretch(at dot: InkDot) -> CGFloat? {
        guard dot.order < upTo, dot.x < front else { return nil }
        let wet = max(0, 1 - (front - dot.x) / 0.22)
        return CGFloat(1 + wet * 0.9)
    }
}
