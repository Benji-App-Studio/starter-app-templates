import PhotosUI
import SwiftUI

/// Loads a picked photo and shrinks it to a JPEG small enough to keep on the device.
enum PhotoData {
    static func load(_ item: PhotosPickerItem, maxSide: CGFloat) async -> Data? {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return nil }
        return await image.shrunk(to: maxSide).jpegData(compressionQuality: 0.8)
    }

    /// A small picture for a tile, made away from the main thread.
    static func thumbnail(_ data: Data, maxSide: CGFloat) async -> UIImage? {
        await UIImage(data: data)?.shrunk(to: maxSide)
    }

    static let failed = Notice(title: "Photo not added", message: "It could not be loaded. Photos in iCloud need a connection.", pose: .phone)
}

private extension UIImage {
    func shrunk(to maxSide: CGFloat) async -> UIImage {
        let longest = max(size.width, size.height)
        guard longest > maxSide else { return self }
        let scale = maxSide / longest
        return await byPreparingThumbnail(ofSize: CGSize(width: size.width * scale, height: size.height * scale)) ?? self
    }
}
