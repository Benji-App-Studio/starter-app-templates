import Foundation

/// One day of a challenge: a topic, the prompt that becomes the journal question, pointers and examples.
struct ChallengeDay: Hashable, Sendable {
    /// Short topic shown in capitals on the day page, e.g. "Little things".
    let topic: String
    let prompt: String
    /// Two or three short tips for answering.
    let pointers: [String]
    /// Two or three example answers.
    let examples: [String]
    /// A short paragraph about the day, shown under the prompt.
    let note: String
}
