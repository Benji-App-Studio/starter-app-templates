import UIKit

/// Image, PDF and thumbnail output for pages.
enum PageRenderer {
    static func image(for page: Page, paper: Bool, scale: CGFloat = 2) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        return UIGraphicsImageRenderer(size: PageGeometry.size, format: format).image { context in
            PageArtwork.draw(page: page, in: context.cgContext, paper: paper)
        }
    }

    static func thumbnailData(for page: Page) -> Data? {
        image(for: page, paper: true, scale: 0.4).jpegData(compressionQuality: 0.75)
    }

    static func pdfData(for pages: [Page], paper: Bool) -> Data {
        UIGraphicsPDFRenderer(bounds: PageGeometry.bounds).pdfData { context in
            for page in pages {
                context.beginPage()
                PageArtwork.draw(page: page, in: context.cgContext, paper: paper)
            }
        }
    }

    /// Writes a file to a temporary folder so the share sheet can hand it on.
    static func temporaryFile(named name: String, data: Data) -> URL? {
        let folder = FileManager.default.temporaryDirectory.appending(path: "Exports", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appending(path: name)
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    static func fileName(_ title: String, suffix: String) -> String {
        let cleaned = title.components(separatedBy: CharacterSet.alphanumerics.inverted.subtracting(.whitespaces))
            .joined()
            .trimmingCharacters(in: .whitespaces)
        return "\(cleaned.isEmpty ? AppConfig.name : cleaned).\(suffix)"
    }
}
