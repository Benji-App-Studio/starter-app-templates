import Foundation

/// The two numbers set in onboarding.
nonisolated enum StepperField: String, Hashable, Sendable {
    case yearlyBooks, dailyMinutes

    var unit: String {
        switch self {
        case .yearlyBooks: "books per year"
        case .dailyMinutes: "minutes per day"
        }
    }

    var range: ClosedRange<Int> {
        switch self {
        case .yearlyBooks: 1...200
        case .dailyMinutes: 5...600
        }
    }

    var step: Int {
        switch self {
        case .yearlyBooks: 1
        case .dailyMinutes: 5
        }
    }
}
