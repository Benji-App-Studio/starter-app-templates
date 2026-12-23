import CoreGraphics
import Foundation

/// Paints and caches the sample stroke for each brush.
enum BrushSamples {
    private static var cache: [String: CGImage] = [:]
    private static let width = 520
    private static let height = 150

    static func image(kind: BrushKind, paint: Paint) -> CGImage? {
        let key = "\(kind.rawValue)-\(paint.hex)"
        if let cached = cache[key] { return cached }
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        let brushWidth: CGFloat = kind == .pencil ? 16 : 46
        let points = (0...60).map { step -> CGPoint in
            let t = CGFloat(step) / 60
            return CGPoint(x: 70 + t * CGFloat(width - 140), y: CGFloat(height) / 2 + sin(t * .pi * 2) * 26)
        }
        var painter = StrokePainter(kind: kind, paint: paint, width: brushWidth, start: points[0])
        _ = painter.begin(in: context)
        for point in points.dropFirst() {
            _ = painter.move(to: point, in: context)
        }
        _ = painter.finish(in: context)

        guard let image = context.makeImage() else { return nil }
        // Soft brushes land at their own opacity on the page; show them the same way.
        let result = kind.defaultOpacity < 1 ? faded(image, alpha: kind.defaultOpacity) ?? image : image
        cache[key] = result
        return result
    }

    private static func faded(_ image: CGImage, alpha: CGFloat) -> CGImage? {
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.setAlpha(alpha)
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()
    }
}
