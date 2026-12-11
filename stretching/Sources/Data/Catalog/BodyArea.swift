import Foundation

/// Where a pose or class works. The Focus filter, search and "Help me choose" all use it.
enum BodyArea: String, CaseIterable, Identifiable, Codable, Sendable {
    case fullBody, hips, back, hamstrings, legs, shoulders, neck

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fullBody: "Full body"
        case .hips: "Hips"
        case .back: "Back"
        case .hamstrings: "Hamstrings"
        case .legs: "Quads and calves"
        case .shoulders: "Shoulders and chest"
        case .neck: "Neck"
        }
    }

    var symbol: String {
        switch self {
        case .fullBody: "figure.stand"
        case .hips: "figure.cooldown"
        case .back: "figure.flexibility"
        case .hamstrings: "figure.yoga"
        case .legs: "figure.walk"
        case .shoulders: "figure.arms.open"
        case .neck: "person.bust"
        }
    }

    /// Extra words search matches, so "glutes" or "lower back" finds the right classes.
    var keywords: [String] {
        switch self {
        case .fullBody: ["full body", "whole body", "everything"]
        case .hips: ["hips", "hip flexors", "glutes", "groin", "inner thighs", "piriformis"]
        case .back: ["back", "lower back", "spine", "upper back", "posture"]
        case .hamstrings: ["hamstrings", "back of the legs", "splits"]
        case .legs: ["quads", "thighs", "calves", "legs", "knees"]
        case .shoulders: ["shoulders", "chest", "arms", "upper body"]
        case .neck: ["neck", "tension", "desk"]
        }
    }
}
