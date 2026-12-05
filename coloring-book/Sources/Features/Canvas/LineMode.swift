import Foundation

/// How brush strokes treat the line art.
enum LineMode: String, CaseIterable, Identifiable {
    /// A stroke stays inside the area it starts in.
    case automatic
    /// A stroke goes wherever the finger goes.
    case freehand

    var id: String { rawValue }

    var title: String {
        switch self {
        case .automatic: "Automatic"
        case .freehand: "Freehand"
        }
    }

    var detail: String {
        switch self {
        case .automatic: "Strokes stay inside the area you start in"
        case .freehand: "Strokes go wherever you draw"
        }
    }
}
