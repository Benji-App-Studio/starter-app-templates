import SwiftUI

/// The seven zones a routine can work on. The order is the order every list shows them in.
enum FaceArea: String, CaseIterable, Identifiable, Sendable {
    case forehead, eyes, nose, mouth, cheek, jawline, neck

    var id: String { rawValue }

    var title: String {
        switch self {
        case .forehead: "Forehead"
        case .eyes: "Eyes"
        case .nose: "Nose"
        case .mouth: "Mouth"
        case .cheek: "Cheek"
        case .jawline: "Jawline"
        case .neck: "Neck"
        }
    }

    var symbol: String {
        switch self {
        case .forehead: "eyebrow"
        case .eyes: "eye"
        case .nose: "nose"
        case .mouth: "mouth"
        case .cheek: "face.smiling"
        case .jawline: "face.dashed"
        case .neck: "person.bust"
        }
    }

    /// The pose that stands for this area on round thumbnails.
    var art: String {
        switch self {
        case .forehead: Art.Exercise.foreheadSweep
        case .eyes: Art.Exercise.eyeFrame
        case .nose: Art.Exercise.bridgeSlide
        case .mouth: Art.Exercise.kissHold
        case .cheek: Art.Exercise.appleLift
        case .jawline: Art.Exercise.jawSweep
        case .neck: Art.Exercise.skyKiss
        }
    }

    var tint: Tint {
        switch self {
        case .forehead: .butter
        case .eyes: .sky
        case .nose: .sage
        case .mouth: .blush
        case .cheek: .peach
        case .jawline: .sage
        case .neck: .sky
        }
    }

    /// Where the zone sits on the front-view face, as a fraction of the picture (0–1).
    var zone: UnitPoint {
        switch self {
        case .forehead: UnitPoint(x: 0.5, y: 0.25)
        case .eyes: UnitPoint(x: 0.5, y: 0.37)
        case .nose: UnitPoint(x: 0.5, y: 0.45)
        case .mouth: UnitPoint(x: 0.5, y: 0.53)
        case .cheek: UnitPoint(x: 0.36, y: 0.46)
        case .jawline: UnitPoint(x: 0.5, y: 0.6)
        case .neck: UnitPoint(x: 0.5, y: 0.7)
        }
    }
}
