import UIKit

/// The paper under the ink: colour, ruling and photos, in page points. The canvas scales it with
/// the zoom so it always sits exactly under the drawing.
final class PageUnderlayView: UIView {
    struct Photo: Equatable {
        let id: UUID
        let data: Data
        let frame: CGRect
    }

    private let rulingLayer = CAShapeLayer()
    private var photoViews: [UUID: UIImageView] = [:]
    private(set) var template: PageTemplate = .plain

    override init(frame: CGRect) {
        super.init(frame: CGRect(origin: .zero, size: PageGeometry.size))
        backgroundColor = UIColor(rgb: Theme.paperHex)
        isUserInteractionEnabled = false
        layer.anchorPoint = .zero
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.35
        layer.shadowRadius = 18
        layer.shadowOffset = CGSize(width: 0, height: 6)
        rulingLayer.fillColor = UIColor(rgb: 0xB8B0A1).cgColor
        rulingLayer.strokeColor = UIColor(rgb: 0xC9C2B4).cgColor
        rulingLayer.lineWidth = 1
        layer.addSublayer(rulingLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    func apply(template: PageTemplate, photos: [Photo]) {
        if template != self.template || rulingLayer.path == nil {
            self.template = template
            rulingLayer.path = Self.rulingPath(template)
        }
        let ids = Set(photos.map(\.id))
        for (id, view) in photoViews where !ids.contains(id) {
            view.removeFromSuperview()
            photoViews[id] = nil
        }
        for photo in photos {
            let view = photoViews[photo.id] ?? {
                let view = UIImageView(image: UIImage(data: photo.data))
                view.contentMode = .scaleAspectFill
                view.clipsToBounds = true
                insertSubview(view, at: 0)
                photoViews[photo.id] = view
                return view
            }()
            view.frame = CGRect(
                x: photo.frame.minX * PageGeometry.size.width,
                y: photo.frame.minY * PageGeometry.size.height,
                width: photo.frame.width * PageGeometry.size.width,
                height: photo.frame.height * PageGeometry.size.height
            )
        }
        // Photos sit on top of the ruling, as they would on a printed sheet.
        rulingLayer.zPosition = -1
    }

    /// Sharper ruling when zoomed in, capped so memory stays small.
    func setZoom(_ zoom: CGFloat) {
        let scale = min(traitCollection.displayScale * zoom, 4)
        if abs(rulingLayer.contentsScale - scale) > 0.01 { rulingLayer.contentsScale = scale }
    }

    private static func rulingPath(_ template: PageTemplate) -> CGPath {
        let path = CGMutablePath()
        let rect = PageGeometry.bounds
        let step = PageGeometry.ruling
        switch template {
        case .plain:
            break
        case .grid:
            var x = step
            while x < rect.maxX {
                path.addRect(CGRect(x: x - 0.5, y: 0, width: 1, height: rect.height))
                x += step
            }
            var y = step
            while y < rect.maxY {
                path.addRect(CGRect(x: 0, y: y - 0.5, width: rect.width, height: 1))
                y += step
            }
        case .dots:
            var y = step
            while y < rect.maxY {
                var x = step
                while x < rect.maxX {
                    path.addEllipse(in: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2))
                    x += step
                }
                y += step
            }
        case .lined:
            var y = step * 3
            while y < rect.maxY - step {
                path.addRect(CGRect(x: step, y: y - 0.5, width: rect.width - step * 2, height: 1))
                y += step
            }
        }
        return path
    }
}
