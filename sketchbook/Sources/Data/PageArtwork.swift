import PencilKit
import UIKit

/// Draws a page the same way everywhere outside the live canvas: thumbnails, image and PDF export.
enum PageArtwork {
    static func drawRuling(_ template: PageTemplate, in context: CGContext, rect: CGRect) {
        let step = PageGeometry.ruling
        context.saveGState()
        context.setStrokeColor(UIColor(rgb: 0xC9C2B4).cgColor)
        context.setFillColor(UIColor(rgb: 0xB8B0A1).cgColor)
        context.setLineWidth(1)
        switch template {
        case .plain:
            break
        case .grid:
            var x = rect.minX + step
            while x < rect.maxX {
                context.move(to: CGPoint(x: x, y: rect.minY))
                context.addLine(to: CGPoint(x: x, y: rect.maxY))
                x += step
            }
            var y = rect.minY + step
            while y < rect.maxY {
                context.move(to: CGPoint(x: rect.minX, y: y))
                context.addLine(to: CGPoint(x: rect.maxX, y: y))
                y += step
            }
            context.strokePath()
        case .dots:
            var y = rect.minY + step
            while y < rect.maxY {
                var x = rect.minX + step
                while x < rect.maxX {
                    context.fillEllipse(in: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2))
                    x += step
                }
                y += step
            }
        case .lined:
            var y = rect.minY + step * 3
            while y < rect.maxY - step {
                context.move(to: CGPoint(x: rect.minX + step, y: y))
                context.addLine(to: CGPoint(x: rect.maxX - step, y: y))
                y += step
            }
            context.strokePath()
        }
        context.restoreGState()
    }

    /// Paper, ruling, photos, then ink. `paper` false leaves a white sheet with no ruling.
    static func draw(page: Page, in context: CGContext, paper: Bool) {
        let rect = PageGeometry.bounds
        context.setFillColor(UIColor(rgb: paper ? Theme.paperHex : 0xFFFFFF).cgColor)
        context.fill(rect)
        if paper { drawRuling(page.template, in: context, rect: rect) }
        for photo in page.sortedPhotos {
            UIImage(data: photo.imageData)?.draw(in: photo.pageFrame)
        }
        inkImage(page.drawing, scale: 2).draw(in: rect)
    }

    /// Ink rendered as it looks in light mode, whatever the app appearance.
    static func inkImage(_ drawing: PKDrawing, scale: CGFloat) -> UIImage {
        var image = UIImage()
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            image = drawing.image(from: PageGeometry.bounds, scale: scale)
        }
        return image
    }
}
