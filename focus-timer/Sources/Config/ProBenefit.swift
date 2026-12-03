import Foundation

/// One line on the Pro paywall: our own art, a short shout and a quiet detail.
struct ProBenefit: Identifiable {
    var id: String { title }
    let icon: String
    let title: String
    let detail: String
}
