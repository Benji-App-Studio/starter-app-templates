import Foundation

/// One loop in the library: its name, SF Symbol, and the hue it lends the mesh and its disc.
struct Sound: Identifiable, Hashable, Sendable {
    let id: SoundID
    let name: String
    let symbol: String
    /// 0xRRGGBB, the same in both appearances.
    let hue: UInt32

    /// The bundled file. Every loop is a 24 s seamless mono AAC made by `scripts/make-sounds.sh`.
    var url: URL? {
        Bundle.main.url(forResource: id.rawValue, withExtension: "m4a")
    }
}
