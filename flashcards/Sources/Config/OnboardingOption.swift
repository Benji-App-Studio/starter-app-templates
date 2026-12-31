import SwiftUI

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    var detail: String?
    var symbol: String?
    var emoji: String?
    /// Tint for the symbol in its tile. Defaults to the accent.
    var tint: Color?
}
