import Foundation

/// What a finger does on the page.
enum CanvasTool: String, CaseIterable, Identifiable {
    case fill, eraser, brush

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fill: "Fill"
        case .eraser: "Eraser"
        case .brush: "Brush"
        }
    }

    var symbol: String {
        switch self {
        case .fill: "drop.fill"
        case .eraser: "eraser"
        case .brush: "paintbrush.pointed"
        }
    }
}
