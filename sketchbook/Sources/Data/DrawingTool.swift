import PencilKit

/// The tools in the tray, left to right.
enum DrawingTool: String, CaseIterable, Identifiable, Codable {
    case eraser, pencil, pen, marker, felt, watercolor, crayon, cut

    var id: String { rawValue }

    var title: String {
        switch self {
        case .eraser: "Eraser"
        case .pencil: "Pencil"
        case .pen: "Fountain pen"
        case .marker: "Marker"
        case .felt: "Felt tip"
        case .watercolor: "Watercolour"
        case .crayon: "Crayon"
        case .cut: "Cut"
        }
    }

    var blurb: String {
        switch self {
        case .eraser: "Rubs out ink where you drag."
        case .pencil: "Soft graphite that shades when you tilt."
        case .pen: "A fountain pen line that swells with speed."
        case .marker: "A broad, see-through highlighter."
        case .felt: "An even line for diagrams and lettering."
        case .watercolor: "Washes that pool and blend."
        case .crayon: "Waxy texture with paper showing through."
        case .cut: "Circle ink to move, copy or delete it."
        }
    }

    var inkType: PKInkingTool.InkType? {
        switch self {
        case .pencil: .pencil
        case .pen: .fountainPen
        case .marker: .marker
        case .felt: .monoline
        case .watercolor: .watercolor
        case .crayon: .crayon
        case .eraser, .cut: nil
        }
    }

    /// Tools that take a size. Cut does not.
    var hasSize: Bool { self != .cut }

    var usesColor: Bool { inkType != nil }

    func pkTool(color: UInt32, size: ToolSize) -> PKTool {
        switch self {
        case .eraser:
            return PKEraserTool(.bitmap, width: size.eraserWidth)
        case .cut:
            return PKLassoTool()
        default:
            let ink = inkType ?? .pen
            let range = ink.validWidthRange
            let width = min(max(ink.defaultWidth * size.factor, range.lowerBound), range.upperBound)
            return PKInkingTool(ink, color: UIColor(rgb: color), width: width)
        }
    }
}
