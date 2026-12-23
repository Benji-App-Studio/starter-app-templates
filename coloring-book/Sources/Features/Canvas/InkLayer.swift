import CoreGraphics
import Foundation

/// The line work of a page: one grey byte per pixel, 255 for paper and 0 for ink, top row first.
/// A pixel can be filled when it is at least `openThreshold`; bundled pages keep every pixel well
/// clear of that value, so the fillable areas are exactly the ones the page was checked with.
final class InkLayer {
    static let openThreshold: UInt8 = 128

    let side: Int
    /// Owned by this layer. `side * side` bytes.
    let gray: UnsafeMutablePointer<UInt8>
    /// The line work as a mask picture: ink is white, paper is black.
    let maskImage: CGImage

    /// Draws `image` to fill a square page. Wide or tall images are cropped to the middle.
    init?(image: CGImage, side: Int) {
        let count = side * side
        let gray = UnsafeMutablePointer<UInt8>.allocate(capacity: count)
        gray.initialize(repeating: 255, count: count)
        guard let context = CGContext(
            data: gray, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else {
            gray.deallocate()
            return nil
        }
        context.interpolationQuality = .high
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        let scale = CGFloat(side) / CGFloat(min(image.width, image.height))
        let width = CGFloat(image.width) * scale
        let height = CGFloat(image.height) * scale
        context.draw(image, in: CGRect(x: (CGFloat(side) - width) / 2, y: (CGFloat(side) - height) / 2, width: width, height: height))
        guard let mask = Self.makeMask(gray: gray, side: side) else {
            gray.deallocate()
            return nil
        }
        self.side = side
        self.gray = gray
        maskImage = mask
    }

    /// A page with no lines, for the blank canvas.
    init?(blankSide side: Int) {
        let count = side * side
        let gray = UnsafeMutablePointer<UInt8>.allocate(capacity: count)
        gray.initialize(repeating: 255, count: count)
        guard let mask = Self.makeMask(gray: gray, side: side) else {
            gray.deallocate()
            return nil
        }
        self.side = side
        self.gray = gray
        maskImage = mask
    }

    isolated deinit {
        gray.deallocate()
    }

    func isOpen(x: Int, y: Int) -> Bool {
        gray[y * side + x] >= Self.openThreshold
    }

    /// The nearest fillable pixel to a tap that landed on a line, within a few pixels.
    func nearestOpen(x: Int, y: Int, reach: Int = 6) -> (x: Int, y: Int)? {
        guard x >= 0, y >= 0, x < side, y < side else { return nil }
        if isOpen(x: x, y: y) { return (x, y) }
        for radius in 1...reach {
            for dy in -radius...radius {
                for dx in -radius...radius where abs(dx) == radius || abs(dy) == radius {
                    let nx = x + dx
                    let ny = y + dy
                    if nx >= 0, ny >= 0, nx < side, ny < side, isOpen(x: nx, y: ny) { return (nx, ny) }
                }
            }
        }
        return nil
    }

    /// The grey picture as it is stored, for saving an imported page.
    func grayImage() -> CGImage? {
        let data = Data(bytes: gray, count: side * side)
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        return CGImage(
            width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: side,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )
    }

    private static func makeMask(gray: UnsafeMutablePointer<UInt8>, side: Int) -> CGImage? {
        let count = side * side
        var inverted = Data(count: count)
        inverted.withUnsafeMutableBytes { raw in
            guard let out = raw.bindMemory(to: UInt8.self).baseAddress else { return }
            for index in 0..<count {
                out[index] = 255 &- gray[index]
            }
        }
        guard let provider = CGDataProvider(data: inverted as CFData) else { return nil }
        return CGImage(
            width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: side,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )
    }
}
