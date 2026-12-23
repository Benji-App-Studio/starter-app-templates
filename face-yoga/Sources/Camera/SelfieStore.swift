import UIKit

/// Progress selfies live as JPEG files in Application Support/Selfies on this device only. The
/// diary keeps the file name; nothing is uploaded and nothing goes to the photo library.
enum SelfieStore {
    /// The long edge a stored selfie is scaled down to. Enough for a full-screen compare.
    private static let maxEdge: CGFloat = 1600
    private static let quality: CGFloat = 0.85

    private static var folder: URL {
        URL.applicationSupportDirectory.appending(path: "Selfies", directoryHint: .isDirectory)
    }

    /// Scales, encodes and writes the image. Returns the file name to keep on the diary entry.
    static func save(_ image: UIImage) throws -> String {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let scale = min(1, maxEdge / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let scaled = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        guard let data = scaled.jpegData(compressionQuality: quality) else { throw CaptureError.noImage }
        let name = "\(UUID().uuidString).jpg"
        try data.write(to: folder.appending(path: name), options: .atomic)
        return name
    }

    static func image(named name: String) -> UIImage? {
        UIImage(contentsOfFile: folder.appending(path: name).path(percentEncoded: false))
    }

    static func delete(_ name: String) {
        try? FileManager.default.removeItem(at: folder.appending(path: name))
    }

    /// Removes every stored selfie. Called by "Delete all data".
    static func deleteAll() {
        try? FileManager.default.removeItem(at: folder)
    }
}
