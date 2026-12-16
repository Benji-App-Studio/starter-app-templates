import SwiftUI

/// The three quiz sections. Each has its own colour on the progress bar and its label, and the
/// section page that closes it uses the same colour.
enum OnboardingSection: String, CaseIterable, Sendable {
    case personality, commands, goals

    var title: String {
        switch self {
        case .personality: "Dog's personality"
        case .commands: "Command skills"
        case .goals: "Training goals"
        }
    }

    var color: Color {
        switch self {
        case .personality: Theme.sectionCaramel
        case .commands: Theme.sectionMint
        case .goals: Theme.sectionSky
        }
    }
}
