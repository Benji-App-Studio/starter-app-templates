import Foundation

enum OnboardingKind: Hashable {
    case welcome
    /// One answer; picking it moves on. The value is the `Profile` key.
    case single(String)
    /// Any number of answers, at least `minimum`, then Continue.
    case multi(String, minimum: Int)
    case name
    case benefits
    case reminders
    case icon
    case theme
    case library
    case goals
}
