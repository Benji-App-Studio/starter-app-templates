import Foundation

/// One answer as a question shows it.
struct AnswerOption: Identifiable, Hashable {
    let id: String
    let title: String
    /// The pose Noa takes when you choose it.
    let art: String
}
