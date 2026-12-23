import CoreGraphics

enum ToolSize: String, CaseIterable, Identifiable, Codable {
    case small, medium, large

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large"
        }
    }

    /// Multiplier on the ink's default width.
    var factor: CGFloat {
        switch self {
        case .small: 0.5
        case .medium: 1
        case .large: 2.2
        }
    }

    var eraserWidth: CGFloat {
        switch self {
        case .small: 8
        case .medium: 24
        case .large: 60
        }
    }

    /// Diameter of the dot that shows the size in the popover.
    var dot: CGFloat {
        switch self {
        case .small: 6
        case .medium: 12
        case .large: 20
        }
    }
}
