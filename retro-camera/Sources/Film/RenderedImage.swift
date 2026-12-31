import CoreGraphics

/// A finished render. `CGImage` is immutable, so it can leave the engine's actor.
nonisolated struct RenderedImage: @unchecked Sendable {
    let cgImage: CGImage

    /// Width over height.
    var aspect: CGFloat { CGFloat(cgImage.width) / CGFloat(cgImage.height) }
}
