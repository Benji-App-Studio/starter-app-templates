import Foundation

/// Ids of the answers kept in `AppModel.answers`. They are saved, so the ids stay.
enum AnswerKey {
    /// "yes" or "no"
    static let regular = "regular"
    /// Symptom ids with commas between them, or "none".
    static let pms = "pms"
    /// "yes": the pill or other hormones
    static let birthControl = "birthControl"
}
