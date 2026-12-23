import Foundation

/// One slide of the paywall's feature carousel.
nonisolated struct PaywallSlide: Identifiable, Sendable {
    var id: String { title }
    let art: Artwork
    let title: String
    let text: String
}
