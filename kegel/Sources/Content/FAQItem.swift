import Foundation

struct FAQItem: Identifiable, Sendable {
    var id: String { question }
    let question: String
    let answer: String
}
