import PhotosUI
import SwiftUI

/// Turns a picked photo into JPEG data no wider than `maxSide`, so SwiftData and the profile file stay small.
enum PhotoLoader {
    static func load(_ item: PhotosPickerItem?, maxSide: CGFloat = 1200) async -> Data? {
        guard let item, let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return nil }
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let resized = UIGraphicsImageRenderer(size: size).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        return resized.jpegData(compressionQuality: 0.8)
    }
}
