import Foundation

enum MilestoneArea: String, CaseIterable, Sendable {
    case social, language, cognitive, movement

    var title: String {
        switch self {
        case .social: "Social and emotional"
        case .language: "Language and communication"
        case .cognitive: "Thinking and learning"
        case .movement: "Movement"
        }
    }
}
