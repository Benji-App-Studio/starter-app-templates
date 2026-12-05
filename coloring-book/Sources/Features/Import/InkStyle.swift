import Foundation

/// How an imported picture becomes line work.
enum InkStyle: String, CaseIterable, Identifiable {
    /// Edges only: outlines you can fill.
    case sketch
    /// The picture in soft grey, for painting over.
    case light
    /// The picture in strong black and white.
    case bold

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sketch: "Sketch"
        case .light: "Light"
        case .bold: "Bold"
        }
    }

    var detail: String {
        switch self {
        case .sketch: "Outlines only. Best for tap to fill."
        case .light: "A pale version of your picture to paint over."
        case .bold: "Strong black and white, for brush work."
        }
    }
}
