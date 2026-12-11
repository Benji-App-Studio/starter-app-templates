import Foundation

/// Cards on Home the person can hide under "Adjust home screen".
enum HomeCard: String, CaseIterable, Identifiable, Sendable {
    case questions, month, journey

    var id: String { rawValue }

    var title: String {
        switch self {
        case .questions: "To know you better"
        case .month: "This month"
        case .journey: "Your first steps"
        }
    }
}
