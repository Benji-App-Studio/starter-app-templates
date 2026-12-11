import Foundation

/// One run of the player, so it can be presented with `fullScreenCover(item:)`.
struct Playback: Identifiable {
    let id = UUID()
    let items: [PlayerItem]
}
