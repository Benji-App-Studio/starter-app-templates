import Foundation

struct Symptom: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let symbol: String
}
