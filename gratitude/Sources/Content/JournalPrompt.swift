import Foundation

/// A question at the top of a journal entry. Prompts without a focus suit everyone.
struct JournalPrompt: Hashable, Sendable {
    let text: String
    var focus: Focus?
}
