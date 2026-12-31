import UIKit

/// Makes a photo small enough to keep on a card.
enum CardPicture {
    nonisolated private static let longestSide: CGFloat = 1_000

    @concurrent static func prepared(from data: Data) async -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let scale = min(1, longestSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
