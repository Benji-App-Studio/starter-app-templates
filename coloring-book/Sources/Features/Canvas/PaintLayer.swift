import CoreGraphics
import Foundation

/// A square of premultiplied RGBA pixels with a drawing context on top. The context is flipped,
/// so drawing uses page coordinates with the origin at the top left, the same as the pixel rows.
final class PaintLayer {
    let side: Int
    let bytesPerRow: Int
    /// Owned by this layer. `side * bytesPerRow` bytes, top row first.
    let data: UnsafeMutablePointer<UInt8>
    let context: CGContext

    init?(side: Int) {
        let bytesPerRow = side * 4
        let data = UnsafeMutablePointer<UInt8>.allocate(capacity: side * bytesPerRow)
        data.initialize(repeating: 0, count: side * bytesPerRow)
        guard let context = CGContext(
            data: data, width: side, height: side, bitsPerComponent: 8, bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            data.deallocate()
            return nil
        }
        context.translateBy(x: 0, y: CGFloat(side))
        context.scaleBy(x: 1, y: -1)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        self.side = side
        self.bytesPerRow = bytesPerRow
        self.data = data
        self.context = context
    }

    isolated deinit {
        data.deallocate()
    }

    var bounds: CGRect { CGRect(x: 0, y: 0, width: side, height: side) }

    func makeImage() -> CGImage? {
        context.makeImage()
    }

    func clear() {
        data.update(repeating: 0, count: side * bytesPerRow)
    }

    func clear(_ rect: PixelRect) {
        for y in rect.minY...rect.maxY {
            (data + y * bytesPerRow + rect.minX * 4).update(repeating: 0, count: rect.width * 4)
        }
    }

    /// Draws a picture upright over the whole layer.
    func draw(_ image: CGImage, alpha: CGFloat = 1, blendMode: CGBlendMode = .normal) {
        context.saveGState()
        context.translateBy(x: 0, y: CGFloat(side))
        context.scaleBy(x: 1, y: -1)
        context.setAlpha(alpha)
        context.setBlendMode(blendMode)
        context.draw(image, in: bounds)
        context.restoreGState()
    }

    /// Limits drawing to the white parts of an upright mask picture until `restoreGState`.
    func clip(to mask: CGImage) {
        context.translateBy(x: 0, y: CGFloat(side))
        context.scaleBy(x: 1, y: -1)
        context.clip(to: bounds, mask: mask)
        context.translateBy(x: 0, y: CGFloat(side))
        context.scaleBy(x: 1, y: -1)
    }

    func bytes(in rect: PixelRect) -> Data {
        var out = Data(count: rect.width * rect.height * 4)
        let rowBytes = rect.width * 4
        out.withUnsafeMutableBytes { raw in
            guard let base = raw.bindMemory(to: UInt8.self).baseAddress else { return }
            for row in 0..<rect.height {
                (base + row * rowBytes).update(from: data + (rect.minY + row) * bytesPerRow + rect.minX * 4, count: rowBytes)
            }
        }
        return out
    }

    func restore(_ bytes: Data, in rect: PixelRect) {
        let rowBytes = rect.width * 4
        bytes.withUnsafeBytes { raw in
            guard let base = raw.bindMemory(to: UInt8.self).baseAddress, raw.count == rowBytes * rect.height else { return }
            for row in 0..<rect.height {
                (data + (rect.minY + row) * bytesPerRow + rect.minX * 4).update(from: base + row * rowBytes, count: rowBytes)
            }
        }
    }

    /// The color at a pixel, or nil where nothing has been painted.
    func paint(atX x: Int, y: Int) -> Paint? {
        guard x >= 0, y >= 0, x < side, y < side else { return nil }
        let pixel = data + y * bytesPerRow + x * 4
        let alpha = Double(pixel[3])
        guard alpha > 8 else { return nil }
        return Paint(red: Double(pixel[0]) / alpha, green: Double(pixel[1]) / alpha, blue: Double(pixel[2]) / alpha)
    }
}
