import Foundation

/// One loop in the library: its name, shelf, icon and the hue it lends the night log.
struct Sound: Identifiable, Hashable, Sendable {
    let id: SoundID
    let name: String
    let category: SoundCategory
    /// 0xRRGGBB, the same in both appearances.
    let hue: UInt32
    /// Free sounds play without a subscription; the rest open the paywall.
    var isFree = false

    /// The illustrated icon in the asset catalog.
    var icon: String { "icon-\(id.rawValue)" }

    /// The bundled file. Every loop is a 24 s seamless mono AAC made by `scripts/make-sounds.sh`.
    var url: URL? {
        Bundle.main.url(forResource: id.rawValue, withExtension: "m4a")
    }
}
