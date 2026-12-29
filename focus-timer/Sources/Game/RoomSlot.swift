import CoreGraphics

/// A fixed place in the room that holds one piece of furniture. Positions are fractions of the
/// room art (its width and height), so the room reads the same at every size.
enum RoomSlot: String, CaseIterable, Codable, Sendable, Identifiable {
    case garland, window, wallArt, backCorner, leftWall, rightWall, rug, frontLeft, frontRight

    var id: String { rawValue }

    /// Name on the pick and purchase cards.
    var title: String {
        switch self {
        case .garland: "HIGH ON THE WALLS"
        case .window: "LEFT WALL WINDOW"
        case .wallArt: "RIGHT WALL HANGING"
        case .backCorner: "COSY CORNER"
        case .leftWall: "AGAINST THE LEFT WALL"
        case .rightWall: "AGAINST THE RIGHT WALL"
        case .rug: "MIDDLE OF THE FLOOR"
        case .frontLeft: "FRONT LEFT"
        case .frontRight: "FRONT RIGHT"
        }
    }

    /// Where the item's centre sits, as a fraction of the room art.
    var center: CGPoint {
        switch self {
        case .garland: CGPoint(x: 0.5, y: 0.2)
        case .window: CGPoint(x: 0.27, y: 0.34)
        case .wallArt: CGPoint(x: 0.73, y: 0.33)
        case .backCorner: CGPoint(x: 0.5, y: 0.36)
        case .leftWall: CGPoint(x: 0.24, y: 0.55)
        case .rightWall: CGPoint(x: 0.74, y: 0.57)
        case .rug: CGPoint(x: 0.52, y: 0.73)
        case .frontLeft: CGPoint(x: 0.2, y: 0.74)
        case .frontRight: CGPoint(x: 0.82, y: 0.72)
        }
    }

    /// Item width as a fraction of the room width.
    var width: CGFloat {
        switch self {
        case .garland: 0.7
        case .window: 0.2
        case .wallArt: 0.17
        case .backCorner: 0.16
        case .leftWall: 0.26
        case .rightWall: 0.34
        case .rug: 0.44
        case .frontLeft: 0.2
        case .frontRight: 0.14
        }
    }

    /// Back-to-front drawing order, so nearer things cover farther ones.
    var depth: Int {
        switch self {
        case .window, .wallArt, .garland: 0
        case .backCorner: 1
        case .leftWall, .rightWall: 2
        case .rug: 3
        case .frontLeft, .frontRight: 5
        }
    }

    /// Hung on a wall rather than standing on the floor.
    var hangs: Bool { depth == 0 }

    /// Where the + marker sits in decorate mode: on the item's middle.
    var marker: CGPoint { center }
}
