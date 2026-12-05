import Foundation

/// A medicine and the dose given, as typed by the parent.
struct MedicationDose: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var name: String
    var dose: String
}
