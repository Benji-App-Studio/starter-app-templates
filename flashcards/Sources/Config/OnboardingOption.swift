import SwiftUI

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    var symbol: String?
    var emoji: String?
    /// Tint for the symbol in its white tile. Defaults to the accent.
    var tint: Color?
    /// Fill level for variable symbols such as "cellularbars" (0...1).
    var level: Double?
}
