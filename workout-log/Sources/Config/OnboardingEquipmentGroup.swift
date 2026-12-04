import Foundation

/// A titled group on the equipment step ("Small weights", "Machines").
struct OnboardingEquipmentGroup: Identifiable, Hashable, Sendable {
    var id: String { title }
    let title: String
    let options: [OnboardingOption]
}
