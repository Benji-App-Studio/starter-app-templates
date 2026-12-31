import UIKit

/// Where the mat lies in one of Noa's drawings. Some poses are drawn higher than others, so the room
/// asks here and puts every mat on the same spot of the floor. It is measured from the drawing, so a
/// new pose needs no number.
enum ArtFloor {
    /// Drawings that look down on the mat. All others look at it from the side.
    static let drawnFromAbove: Set<String> = ["noa-supine-twist"]

    private static var known: [String: CGFloat] = [:]

    /// The front edge of the mat, 0 at the top of the drawing and 1 at its bottom.
    static func front(of art: String) -> CGFloat {
        if let value = known[art] { return value }
        let value = UIImage(named: art).flatMap(\.cgImage).flatMap(lowestRow) ?? 1
        known[art] = value
        return value
    }

    private static func lowestRow(of image: CGImage) -> CGFloat? {
        let side = 160
        var alpha = [UInt8](repeating: 0, count: side * side)
        let isDrawn = alpha.withUnsafeMutableBytes { bytes in
            guard let context = CGContext(data: bytes.baseAddress, width: side, height: side, bitsPerComponent: 8,
                                          bytesPerRow: side, space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn, let last = alpha.lastIndex(where: { $0 > 100 }) else { return nil }
        return CGFloat(last / side + 1) / CGFloat(side)
    }
}
