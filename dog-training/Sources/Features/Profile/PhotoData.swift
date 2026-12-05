import PhotosUI
import SwiftUI

/// Loads a picked photo and shrinks it to a JPEG small enough to keep on the device.
enum PhotoData {
    static func load(_ item: PhotosPickerItem, maxSide: CGFloat) async -> Data? {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return nil }
        let longest = max(image.size.width, image.size.height)
        guard longest > maxSide else { return image.jpegData(compressionQuality: 0.8) }
        let scale = maxSide / longest
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let thumb = await image.byPreparingThumbnail(ofSize: size) ?? image
        return thumb.jpegData(compressionQuality: 0.8)
    }
}
