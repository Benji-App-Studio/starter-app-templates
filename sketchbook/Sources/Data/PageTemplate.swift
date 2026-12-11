import Foundation

/// The ruling printed on a page under the ink.
enum PageTemplate: String, CaseIterable, Identifiable, Codable {
    case plain, grid, dots, lined

    var id: String { rawValue }

    var title: String {
        switch self {
        case .plain: "Plain"
        case .grid: "Grid"
        case .dots: "Dots"
        case .lined: "Lined"
        }
    }

    var symbol: String {
        switch self {
        case .plain: "square"
        case .grid: "squareshape.split.3x3"
        case .dots: "circle.grid.3x3"
        case .lined: "line.3.horizontal"
        }
    }
}
