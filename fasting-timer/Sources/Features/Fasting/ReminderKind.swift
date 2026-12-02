import Foundation

/// The two notifications a person can turn on. The pre-prompt is opened for one of them and
/// switches that one on when permission is given.
enum ReminderKind: String, Identifiable {
    /// The moment the running fast reaches its goal.
    case goalAlert
    /// Every day at the usual start time.
    case startReminder

    var id: String { rawValue }
}
