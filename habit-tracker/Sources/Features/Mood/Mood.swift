import SwiftUI

/// How the day felt, picked from the floating smiley. Six faces, best first.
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

    /// 0 (low) … 1 (high), for the mood chart and the meter.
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

    /// How much this mood weighs on the stress meter, 0 … 1.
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

    @MainActor var color: Color {
        switch self {
        case .great: HabitColor.butter.solid
        case .good: HabitColor.mint.solid
        case .calm: HabitColor.sky.solid
        case .tired: HabitColor.lavender.solid
        case .sad: HabitColor.teal.solid
        case .angry: HabitColor.coral.solid
        }
    }
}
