import SwiftUI

/// "I choose an alternative": what the person does with the craving.
nonisolated enum CravingStrategy: String, Codable, CaseIterable, Identifiable, Sendable {
    case letGo, motivated, breathe, water, aware, smoke

    var id: String { rawValue }

    var title: String {
        switch self {
        case .letGo: "I let the craving go"
        case .motivated: "I get motivated"
        case .breathe: "I breathe"
        case .water: "I drink water"
        case .aware: "I smoke with awareness"
        case .smoke: "I smoke"
        }
    }

    var symbol: String {
        switch self {
        case .letGo: "leaf"
        case .motivated: "flame"
        case .breathe: "wind"
        case .water: "drop"
        case .aware: "eye"
        case .smoke: "smoke"
        }
    }

    @MainActor var tint: Color {
        switch self {
        case .letGo: Theme.mint
        case .motivated: Theme.coral
        case .breathe: Theme.accent
        case .water: Color(light: 0x2E9BD6, dark: 0x6CC4F2)
        case .aware: Theme.lilac
        case .smoke: Theme.muted
        }
    }

    /// The craving still counts as overcome unless the person smoked.
    var overcomes: Bool { self != .aware && self != .smoke }

    /// The last button of the craving flow, which says what comes next.
    func nextTitle(overcame: Bool) -> String {
        switch self {
        case .breathe where !overcame: "Start breathing"
        case .motivated where !overcame: "Get motivated"
        case .aware, .smoke: "Log it"
        default: "Done"
        }
    }

    /// "Awesome!" feedback after choosing.
    var feedback: String {
        switch self {
        case .letGo: "You watched it rise and let it pass. That's a real skill, and it gets easier each time."
        case .motivated: "Remembering why you started is one of the strongest moves you have."
        case .breathe: "A few slow breaths give the craving time to fade on its own."
        case .water: "A glass of water keeps your hands and mouth busy while the wave passes."
        case .aware: "Noticing every detail of this cigarette helps you understand what you're really looking for."
        case .smoke: "It happens. Logging it honestly is already a step forward."
        }
    }
}
