import Foundation

/// The goal picked in onboarding and under Me › Training Goals.
enum TrainingGoal: String, CaseIterable, Identifiable, Sendable {
    case slim, tighten, wrinkle, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .slim: "Face Slim"
        case .tighten: "Skin Tighten"
        case .wrinkle: "Anti Wrinkle"
        case .other: "Face Glow"
        }
    }

    var detail: String {
        switch self {
        case .slim: "A lighter, more lifted contour"
        case .tighten: "Firmer, lifted skin"
        case .wrinkle: "Softer fine lines"
        case .other: "Relax the face and brighten the skin"
        }
    }

    var art: String {
        switch self {
        case .slim: Art.Exercise.jawSweep
        case .tighten: Art.Exercise.skyKiss
        case .wrinkle: Art.Exercise.foreheadSweep
        case .other: Art.Exercise.palmGlide
        }
    }
}
