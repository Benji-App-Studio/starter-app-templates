import Foundation

extension LogKind {
    /// The drawn piece that stands for this kind in the nest; sleeps are rope, and what is not tied to an
    /// hour stays out.
    var twigArt: String? {
        switch self {
        case .breastfeed, .bottle, .combo, .solids, .nutrition: "art-twig-blossom"
        case .diaper: "art-twig-down"
        case .pump: "art-twig-berries"
        case .routine, .parentRoutine, .hydration, .mood: "art-sprig"
        default: nil
        }
    }
}
