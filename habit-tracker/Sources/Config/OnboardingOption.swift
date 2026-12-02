import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// SF Symbol shown on the tile.
    let symbol: String
    /// A second, quieter line on the tile, e.g. the time a check-in option stands for.
    var detail: String?
}
