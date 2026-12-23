import CoreGraphics

/// Flattens a page into one picture: white paper, the paint, then the line work in its color.
enum PageCompositor {
    static func image(paint: CGImage?, inkMask: CGImage, outline: Paint, side: Int) -> CGImage? {
        guard let context = CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else { return nil }
        let bounds = CGRect(x: 0, y: 0, width: side, height: side)
        context.interpolationQuality = .high
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(bounds)
        if let paint { context.draw(paint, in: bounds) }
        context.clip(to: bounds, mask: inkMask)
        context.setFillColor(outline.cgColor)
        context.fill(bounds)
        return context.makeImage()
    }
}
