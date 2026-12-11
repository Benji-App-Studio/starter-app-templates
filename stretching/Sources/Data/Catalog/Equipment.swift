import Foundation

/// Props a class can use. Every class works without them; the filter finds classes that suggest one.
enum Equipment: String, CaseIterable, Identifiable, Codable, Sendable {
    case none, blocks, chair, foamRoller, pillow, strap, wall

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "No props"
        case .blocks: "Blocks"
        case .chair: "Chair"
        case .foamRoller: "Foam roller"
        case .pillow: "Pillow"
        case .strap: "Strap"
        case .wall: "Wall"
        }
    }

    /// What to use when you do not own the prop.
    var substitute: String? {
        switch self {
        case .none: nil
        case .blocks: "Two thick books"
        case .chair: "A sofa arm or a sturdy stool"
        case .foamRoller: "A rolled towel"
        case .pillow: "A folded blanket"
        case .strap: "A belt or a towel"
        case .wall: nil
        }
    }
}
