import UIKit

/// Reads pictures as plain bytes (red, green, blue, alpha) and writes them back.
nonisolated enum PixelBuffer {
    private static let info = CGImageAlphaInfo.premultipliedLast.rawValue

    /// The drawn part of a picture, in the middle of a square with its longer side from edge to edge.
    static func cut(_ image: UIImage, side: Int) -> [UInt8] {
        let raw = bytes(of: image, side: side, in: CGRect(x: 0, y: 0, width: side, height: side))
        var (left, right, top, bottom) = (side, -1, side, -1)
        for y in 0..<side {
            for x in 0..<side where raw[(y * side + x) * 4 + 3] > 100 {
                left = min(left, x)
                right = max(right, x)
                top = min(top, y)
                bottom = max(bottom, y)
            }
        }
        guard right >= left, bottom >= top else { return raw }
        let zoom = Double(side) / Double(max(right - left, bottom - top) + 1)
        let middle = (x: Double(left + right + 1) / 2, y: Double(top + bottom + 1) / 2)
        return bytes(of: image, side: side, in: CGRect(
            x: Double(side) / 2 - middle.x * zoom, y: Double(side) / 2 - middle.y * zoom,
            width: Double(side) * zoom, height: Double(side) * zoom
        ))
    }

    /// 0 (black) to 1 (white) at a point.
    static func light(_ bytes: [UInt8], _ index: Int) -> Double {
        (0.3 * Double(bytes[index * 4]) + 0.59 * Double(bytes[index * 4 + 1]) + 0.11 * Double(bytes[index * 4 + 2])) / 255
    }

    static func image(from bytes: [UInt8], side: Int) -> UIImage {
        var bytes = bytes
        let picture = bytes.withUnsafeMutableBytes { buffer in
            CGContext(
                data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info
            )?.makeImage()
        }
        return picture.map { UIImage(cgImage: $0) } ?? UIImage()
    }

    private static func bytes(of image: UIImage, side: Int, in frame: CGRect) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let picture = image.cgImage, let context = CGContext(
                data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info
            ) else { return }
            context.interpolationQuality = .high
            // Core Graphics counts up from the bottom; the frame counts down from the top.
            context.draw(picture, in: CGRect(x: frame.minX, y: CGFloat(side) - frame.maxY, width: frame.width, height: frame.height))
        }
        return bytes
    }
}
