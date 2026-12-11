import CoreGraphics
import Foundation
import SwiftData

/// A photo placed on a page, under the ink. Its frame is a fraction of the page so it survives
/// any page size.
@Model
final class PagePhoto {
    var id: UUID
    @Attribute(.externalStorage) var imageData: Data
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var createdAt: Date
    var page: Page?

    init(imageData: Data, frame: CGRect) {
        id = UUID()
        self.imageData = imageData
        x = frame.minX
        y = frame.minY
        width = frame.width
        height = frame.height
        createdAt = .now
    }

    /// Fraction of the page, 0...1 on each axis.
    var unitFrame: CGRect {
        get { CGRect(x: x, y: y, width: width, height: height) }
        set {
            x = newValue.minX
            y = newValue.minY
            width = newValue.width
            height = newValue.height
        }
    }

    /// In page points.
    var pageFrame: CGRect {
        CGRect(
            x: x * PageGeometry.size.width,
            y: y * PageGeometry.size.height,
            width: width * PageGeometry.size.width,
            height: height * PageGeometry.size.height
        )
    }
}
