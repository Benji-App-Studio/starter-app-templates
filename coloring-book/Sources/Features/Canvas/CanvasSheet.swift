import Foundation

/// The sheets the canvas can raise.
enum CanvasSheet: String, Identifiable {
    case colors, options, brush, menu

    var id: String { rawValue }
}
