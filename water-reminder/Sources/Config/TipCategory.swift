import Foundation

enum TipCategory: String, CaseIterable, Identifiable, Sendable {
    case hydration, lifehacks, sips, health

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hydration: "Hydration"
        case .lifehacks: "Lifehacks"
        case .sips: "Tasty Sips"
        case .health: "Health"
        }
    }

    /// 0xRRGGBB for the section title.
    var color: UInt32 {
        switch self {
        case .hydration: 0x2F8FF2
        case .lifehacks: 0xE0567A
        case .sips: 0x1FAE8C
        case .health: 0x8B5BD6
        }
    }
}
