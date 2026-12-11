import CoreGraphics
import Foundation

/// The areas of the drawn head. Each one has a place on the front or back view, in a 0–1 square.
nonisolated enum PainZone: String, CaseIterable, Codable, Identifiable, Sendable {
    case foreheadLeft, foreheadRight, templeLeft, templeRight, eyeLeft, eyeRight, jawLeft, jawRight
    case crown, backLeft, backRight, baseLeft, baseRight, neck

    var id: String { rawValue }

    enum Side: String, CaseIterable, Identifiable {
        case front, back
        var id: String { rawValue }
        var title: String { self == .front ? "Front" : "Back" }
    }

    var side: Side {
        switch self {
        case .crown, .backLeft, .backRight, .baseLeft, .baseRight, .neck: .back
        default: .front
        }
    }

    /// Left and right are the person's own, so on the front view their left is drawn on the right.
    var title: String {
        switch self {
        case .foreheadLeft: "Forehead, left"
        case .foreheadRight: "Forehead, right"
        case .templeLeft: "Temple, left"
        case .templeRight: "Temple, right"
        case .eyeLeft: "Around the left eye"
        case .eyeRight: "Around the right eye"
        case .jawLeft: "Jaw, left"
        case .jawRight: "Jaw, right"
        case .crown: "Top of the head"
        case .backLeft: "Back of the head, left"
        case .backRight: "Back of the head, right"
        case .baseLeft: "Base of the skull, left"
        case .baseRight: "Base of the skull, right"
        case .neck: "Neck"
        }
    }

    /// The zone's rectangle in the 0–1 square of its view. Ellipses are drawn in it and clipped to
    /// the head outline.
    var rect: CGRect {
        switch self {
        case .foreheadRight: CGRect(x: 0.22, y: 0.10, width: 0.28, height: 0.22)
        case .foreheadLeft: CGRect(x: 0.50, y: 0.10, width: 0.28, height: 0.22)
        case .templeRight: CGRect(x: 0.10, y: 0.28, width: 0.18, height: 0.20)
        case .templeLeft: CGRect(x: 0.72, y: 0.28, width: 0.18, height: 0.20)
        case .eyeRight: CGRect(x: 0.28, y: 0.34, width: 0.21, height: 0.15)
        case .eyeLeft: CGRect(x: 0.51, y: 0.34, width: 0.21, height: 0.15)
        case .jawRight: CGRect(x: 0.18, y: 0.56, width: 0.26, height: 0.22)
        case .jawLeft: CGRect(x: 0.56, y: 0.56, width: 0.26, height: 0.22)
        case .crown: CGRect(x: 0.26, y: 0.06, width: 0.48, height: 0.22)
        case .backLeft: CGRect(x: 0.14, y: 0.28, width: 0.36, height: 0.26)
        case .backRight: CGRect(x: 0.50, y: 0.28, width: 0.36, height: 0.26)
        case .baseLeft: CGRect(x: 0.20, y: 0.54, width: 0.30, height: 0.20)
        case .baseRight: CGRect(x: 0.50, y: 0.54, width: 0.30, height: 0.20)
        case .neck: CGRect(x: 0.36, y: 0.76, width: 0.28, height: 0.20)
        }
    }

    static func zones(on side: Side) -> [PainZone] {
        allCases.filter { $0.side == side }
    }
}
