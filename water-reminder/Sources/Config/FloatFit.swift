import CoreGraphics

/// How a friend sits in the swim ring, as parts of its picture.
struct FloatFit: Hashable, Sendable {
    /// Where the water line is, from the top of the picture.
    var waist: CGFloat = 0.66
    /// The middle of the body, from the left of the picture.
    var center: CGFloat = 0.5
    /// Half the ring's width, as a part of the picture's height.
    var ring: CGFloat = 0.34
    /// False for a friend who is drawn with a ring already.
    var hasRing = true
}
