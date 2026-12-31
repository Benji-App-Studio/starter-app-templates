import Foundation

/// What the paywall is about: the thing you tapped, so its words and Noa's pose fit.
enum PaywallTopic: Hashable, Identifiable {
    /// The program from your answers.
    case yourProgram(StretchProgram)
    case program(StretchProgram)
    case stretchClass(StretchClass)
    /// Opened from Settings.
    case everything

    var id: Self { self }

    var headline: String {
        switch self {
        case .yourProgram(let program):
            PaywallConfig.headline.replacingOccurrences(of: "{program}", with: program.title)
        case .program(let program): "Unlock \(program.title)"
        case .stretchClass(let item): "Unlock \(item.title)"
        case .everything: "Unlock every class"
        }
    }

    var art: String {
        switch self {
        case .yourProgram(let program), .program(let program): program.art
        case .stretchClass(let item): item.art
        case .everything: "noa-side-bend"
        }
    }
}
