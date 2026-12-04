import SwiftUI

/// The solid extras drawn in a darker shade of the drink: a mug's handle, a takeaway lid, a bottle
/// cap, a can's rim, a glass's stem and foot, a teacup's handle and saucer.
nonisolated struct CupAccessory: Shape {
    let style: CupStyle

    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }
        func box(_ x: CGFloat, _ y: CGFloat, _ bw: CGFloat, _ bh: CGFloat) -> CGRect {
            CGRect(origin: p(x, y), size: CGSize(width: bw * w, height: bh * h))
        }
        var path = Path()
        switch style {
        case .glass, .tall:
            break
        case .mug:
            var handle = Path()
            handle.addRoundedRect(in: box(0.66, 0.32, 0.3, 0.42), cornerSize: CGSize(width: 0.15 * w, height: 0.15 * w))
            path.addPath(handle.strokedPath(StrokeStyle(lineWidth: 0.09 * w)))
        case .teacup:
            var handle = Path()
            handle.addEllipse(in: box(0.7, 0.38, 0.24, 0.24))
            path.addPath(handle.strokedPath(StrokeStyle(lineWidth: 0.07 * w)))
            path.addRoundedRect(in: box(0, 0.9, 0.86, 0.08), cornerSize: CGSize(width: 0.04 * h, height: 0.04 * h))
        case .takeaway:
            path.addRoundedRect(in: box(0.06, 0.04, 0.88, 0.13), cornerSize: CGSize(width: 0.05 * w, height: 0.05 * w))
        case .bottle:
            path.addRoundedRect(in: box(0.34, 0, 0.32, 0.09), cornerSize: CGSize(width: 0.04 * w, height: 0.04 * w))
        case .can:
            path.addRoundedRect(in: box(0.24, 0.03, 0.52, 0.07), cornerSize: CGSize(width: 0.03 * w, height: 0.03 * w))
        case .stemmed:
            path.addRect(box(0.47, 0.58, 0.06, 0.34))
            path.addRoundedRect(in: box(0.26, 0.92, 0.48, 0.07), cornerSize: CGSize(width: 0.035 * h, height: 0.035 * h))
        }
        return path
    }
}
