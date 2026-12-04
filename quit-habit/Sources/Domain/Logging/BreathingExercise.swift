import SwiftUI

/// The four breathing exercises. Only Calm is free.
nonisolated enum BreathingExercise: String, Codable, CaseIterable, Identifiable, Sendable {
    case calm, energy, heal, focus

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    @MainActor var tint: Color {
        switch self {
        case .calm: Color(light: 0x3F7FE0, dark: 0x6FA3FF)
        case .energy: Color(light: 0xE0A21E, dark: 0xFFC94D)
        case .heal: Color(light: 0x1E9E8F, dark: 0x4FD6C4)
        case .focus: Color(light: 0x7B5CD6, dark: 0xB59CFF)
        }
    }

    var symbol: String {
        switch self {
        case .calm: "water.waves"
        case .energy: "bolt"
        case .heal: "leaf"
        case .focus: "scope"
        }
    }

    /// Seconds in, hold, out, hold.
    var pattern: [BreathPhase] {
        switch self {
        case .calm: [.inhale(4), .exhale(6)]
        case .energy: [.inhale(3), .exhale(3)]
        case .heal: [.inhale(4), .hold(7), .exhale(8)]
        case .focus: [.inhale(4), .hold(4), .exhale(4), .hold(4)]
        }
    }

    var cycleSeconds: Int { pattern.reduce(0) { $0 + $1.seconds } }

    /// Sessions last about two minutes.
    var breaths: Int { max(1, 120 / cycleSeconds) }
    var totalSeconds: Int { breaths * cycleSeconds }

    var subtitle: String {
        switch self {
        case .calm: "Slow down when a craving hits"
        case .energy: "A quick lift for a slow afternoon"
        case .heal: "A long out-breath to unwind"
        case .focus: "Box breathing to clear your head"
        }
    }

    /// What it's for, in everyday terms only.
    var benefits: String {
        switch self {
        case .calm: "A longer out-breath than in-breath gives you a steady rhythm to follow until the urge fades."
        case .energy: "Short, even breaths make a lively two-minute break, a good swap for a cigarette break."
        case .heal: "Counting a long hold and a longer exhale keeps your mind busy and your hands still."
        case .focus: "Four equal sides, like a box. Easy to remember anywhere, even in a meeting."
        }
    }

    var isPremium: Bool { self != .calm }
}
