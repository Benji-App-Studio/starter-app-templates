import Foundation

/// What the person wants to feel more grateful for. Picked in onboarding, used to choose prompts.
enum Focus: String, CaseIterable, Identifiable, Codable, Sendable {
    case myself, health, relationships, career, finances, faith

    var id: String { rawValue }

    var title: String {
        switch self {
        case .myself: "Myself"
        case .health: "Health"
        case .relationships: "Relationships"
        case .career: "Career"
        case .finances: "Finances"
        case .faith: "Faith & Spirituality"
        }
    }

    /// Spot illustration in the asset catalog.
    var art: String {
        switch self {
        case .myself: "icon-myself"
        case .health: "icon-health"
        case .relationships: "icon-relationships"
        case .career: "icon-career"
        case .finances: "icon-finances"
        case .faith: "icon-faith"
        }
    }
}
