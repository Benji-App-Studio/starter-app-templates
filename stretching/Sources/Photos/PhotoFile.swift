import PhotosUI
import SwiftUI
import UIKit

/// Reads and shrinks photos away from the main thread, so a large photo never holds up a screen.
nonisolated enum PhotoFile {
    /// The largest side of a stored photo, in pixels.
    static let storedSide: CGFloat = 1600

    static let unreadable = Notice(
        title: "This photo did not open",
        message: "If it is in iCloud, check your connection and try again, or choose another photo."
    )

    /// The chosen photo, ready to store. Nil when it could not be read.
    static func load(_ item: PhotosPickerItem) async -> Data? {
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return await compressed(data)
    }

    /// A smaller JPEG of `data`. Nil when it is not a picture.
    @concurrent static func compressed(_ data: Data) async -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let scale = min(1, storedSide / max(image.size.width, image.size.height, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.82) { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    /// The picture in `data`, no larger than `side` pixels.
    @concurrent static func picture(_ data: Data, side: CGFloat) async -> UIImage? {
        guard let image = UIImage(data: data) else { return nil }
        let scale = min(1, side / max(image.size.width, image.size.height, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return await image.byPreparingThumbnail(ofSize: size)
    }
}
