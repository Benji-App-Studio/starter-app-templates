import CoreGraphics
import Observation

/// Where the page sits on the desk: zoom and pan from two-finger gestures.
@Observable
final class CanvasViewport {
    static let maxScale: CGFloat = 8
    /// How far past the desk edge the page may be dragged, in points.
    static let slack: CGFloat = 48

    private(set) var scale: CGFloat = 1
    private(set) var offset: CGSize = .zero
    /// The side of the page at scale 1, set by the surface when it lays out.
    var baseSide: CGFloat = 1

    var isZoomed: Bool { scale > 1.01 }

    /// Zooms by `factor` keeping the point under the fingers still. `anchor` is measured from the
    /// centre of the desk.
    func zoom(by factor: CGFloat, anchor: CGPoint) {
        let target = min(max(scale * factor, 1), Self.maxScale)
        let applied = target / scale
        offset = CGSize(
            width: anchor.x - (anchor.x - offset.width) * applied,
            height: anchor.y - (anchor.y - offset.height) * applied
        )
        scale = target
        clamp()
    }

    func pan(by translation: CGPoint) {
        offset = CGSize(width: offset.width + translation.x, height: offset.height + translation.y)
        clamp()
    }

    func reset() {
        scale = 1
        offset = .zero
    }

    /// A point on the desk, measured from its centre, as page pixels.
    func pagePoint(_ point: CGPoint, pageSide: Int) -> CGPoint {
        let x = (point.x - offset.width) / scale + baseSide / 2
        let y = (point.y - offset.height) / scale + baseSide / 2
        let ratio = CGFloat(pageSide) / baseSide
        return CGPoint(x: x * ratio, y: y * ratio)
    }

    /// A page pixel as an offset from the centre of the desk, for marks drawn over the page.
    func deskOffset(_ point: CGPoint, pageSide: Int) -> CGSize {
        let ratio = baseSide / CGFloat(pageSide)
        return CGSize(
            width: (point.x * ratio - baseSide / 2) * scale + offset.width,
            height: (point.y * ratio - baseSide / 2) * scale + offset.height
        )
    }

    private func clamp() {
        let limit = (scale - 1) * baseSide / 2 + (scale > 1 ? Self.slack : 0)
        offset = CGSize(
            width: min(max(offset.width, -limit), limit),
            height: min(max(offset.height, -limit), limit)
        )
    }
}
