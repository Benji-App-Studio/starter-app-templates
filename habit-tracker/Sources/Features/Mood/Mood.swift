import SwiftUI

/// How the day felt. Six faces, best first.
nonisolated enum Mood: Int, CaseIterable, Identifiable, Sendable {
    case great, good, calm, tired, sad, angry

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .great: "Great"
        case .good: "Good"
        case .calm: "Calm"
        case .tired: "Tired"
        case .sad: "Sad"
        case .angry: "Angry"
        }
    }

    /// The face in `Moods` in the asset catalog.
    var asset: String { "mood-\(String(describing: self))" }

    /// 0 (low) … 1 (high), for the line on the mood page.
    var score: Double {
        switch self {
        case .great: 1
        case .good: 0.8
        case .calm: 0.6
        case .tired: 0.4
        case .sad: 0.2
        case .angry: 0
        }
    }

    /// How heavy this mood makes the week, 0 … 1.
    var strain: Double {
        switch self {
        case .great: 0.05
        case .good: 0.15
        case .calm: 0.2
        case .tired: 0.6
        case .sad: 0.75
        case .angry: 0.95
        }
    }

    var ink: HabitColor {
        switch self {
        case .great: .butter
        case .good: .mint
        case .calm: .sky
        case .tired: .lavender
        case .sad: .teal
        case .angry: .coral
        }
    }
}
