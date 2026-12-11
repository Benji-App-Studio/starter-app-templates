import SwiftUI
import UIKit

/// A stored photo, filled into its frame.
struct PhotoThumb: View {
    let data: Data

    var body: some View {
        if let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            Theme.well
        }
    }

    /// Shrinks a photo to a sensible size before it is stored.
    static func compressed(_ data: Data, maxSide: CGFloat = 1600) -> Data {
        guard let image = UIImage(data: data) else { return data }
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let resized = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        return resized.jpegData(compressionQuality: 0.82) ?? data
    }
}
