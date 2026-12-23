import Foundation

struct SymptomGroup: Identifiable, Sendable {
    var id: String { title }
    let title: String
    let symptoms: [Symptom]
}
