import CoreGraphics

/// A rectangle of whole pixels, inclusive on every edge, with the origin at the top left.
struct PixelRect: Equatable {
    var minX: Int
    var minY: Int
    var maxX: Int
    var maxY: Int

    var width: Int { maxX - minX + 1 }
    var height: Int { maxY - minY + 1 }

    init(minX: Int, minY: Int, maxX: Int, maxY: Int) {
        self.minX = minX
        self.minY = minY
        self.maxX = maxX
        self.maxY = maxY
    }

    /// The pixels a rect in page coordinates touches.
    init(_ rect: CGRect) {
        minX = Int(rect.minX.rounded(.down))
        minY = Int(rect.minY.rounded(.down))
        maxX = Int(rect.maxX.rounded(.up))
        maxY = Int(rect.maxY.rounded(.up))
    }

    func union(_ other: PixelRect) -> PixelRect {
        PixelRect(
            minX: min(minX, other.minX),
            minY: min(minY, other.minY),
            maxX: max(maxX, other.maxX),
            maxY: max(maxY, other.maxY)
        )
    }

    func expanded(by amount: Int) -> PixelRect {
        PixelRect(minX: minX - amount, minY: minY - amount, maxX: maxX + amount, maxY: maxY + amount)
    }

    /// Clipped to a square page; nil when nothing is left.
    func clamped(toSide side: Int) -> PixelRect? {
        let rect = PixelRect(minX: max(minX, 0), minY: max(minY, 0), maxX: min(maxX, side - 1), maxY: min(maxY, side - 1))
        return rect.width > 0 && rect.height > 0 ? rect : nil
    }
}
