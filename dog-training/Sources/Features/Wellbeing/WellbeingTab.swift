import Foundation

enum WellbeingTab: String, CaseIterable, Identifiable {
    case hygiene, relaxation, sounds

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hygiene: "Hygiene"
        case .relaxation: "Relaxation"
        case .sounds: "Sounds"
        }
    }
}
