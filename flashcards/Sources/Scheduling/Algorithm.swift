import Foundation

/// The learning-algorithm presets a deck can use. Each is a set of SM-2 parameters.
nonisolated enum Algorithm: String, CaseIterable, Identifiable, Sendable {
    case fast, general, language, medical

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fast: "Fast review"
        case .general: "General spaced repetition"
        case .language: "Language learning"
        case .medical: "Medical learning"
        }
    }

    var summary: String {
        switch self {
        case .fast: "Short gaps for cramming before a test. Cards come back within days."
        case .general: "Classic spaced repetition. Gaps grow from a day to months."
        case .language: "Gentler growth with more reviews, for vocabulary that fades fast."
        case .medical: "Small steps and a strict penalty for misses, for dense facts."
        }
    }

    var symbol: String {
        switch self {
        case .fast: "hare"
        case .general: "arrow.triangle.2.circlepath"
        case .language: "character.bubble"
        case .medical: "cross.case"
        }
    }

    /// General and Fast are free; the other presets come with Pro.
    var isPro: Bool { self == .language || self == .medical }
}
