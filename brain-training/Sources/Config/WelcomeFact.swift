import Foundation

/// One true fact on the welcome page: a big value between laurels and a short label under it.
struct WelcomeFact: Identifiable, Hashable, Sendable {
    let value: String
    let label: String

    var id: String { label }
}
