import Foundation

/// One line on the welcome step: what the app does.
struct WelcomePoint: Identifiable, Hashable {
    var id: String { title }
    let symbol: String
    let title: String
    let body: String
}
