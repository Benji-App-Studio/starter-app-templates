import SwiftUI

/// The six tiles under "I feel like smoking".
enum ActionTile: String, CaseIterable, Identifiable {
    case overcame, smoked, memory, breathe, motivated, substitutes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overcame: "I overcame a craving"
        case .smoked: "I smoked"
        case .memory: "I write a memory"
        case .breathe: "I breathe"
        case .motivated: "I get motivated"
        case .substitutes: "I configure my substitutes"
        }
    }

    var symbol: String {
        switch self {
        case .overcame: "shield.checkered"
        case .smoked: "smoke"
        case .memory: "square.and.pencil"
        case .breathe: "wind"
        case .motivated: "sun.max"
        case .substitutes: "pills"
        }
    }

    var tint: Color {
        switch self {
        case .overcame: Theme.accent
        case .smoked: Theme.lilac
        case .memory: Theme.coral
        case .breathe: Theme.mint
        case .motivated: Theme.sun
        case .substitutes: Theme.secondary
        }
    }

    var sheet: MainSheet {
        switch self {
        case .overcame: .craving(overcame: true)
        case .smoked: .smoked
        case .memory: .memory
        case .breathe: .breathe
        case .motivated: .motivation
        case .substitutes: .substitutes
        }
    }
}
