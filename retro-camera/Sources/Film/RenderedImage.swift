import CoreGraphics
import Foundation

/// A finished render. `CGImage` is immutable, so it can leave the engine's actor.
nonisolated struct RenderedImage: @unchecked Sendable {
    let cgImage: CGImage

    var size: CGSize { CGSize(width: cgImage.width, height: cgImage.height) }
}
