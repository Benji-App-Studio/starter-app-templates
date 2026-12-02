import Foundation

/// One sound in a mix with its level, 0.1...1.
nonisolated struct MixSound: Codable, Hashable, Sendable {
    let id: SoundID
    var volume: Double

    /// A newly added sound starts here.
    static let defaultVolume = 0.7
    /// Dragging never takes a sound below this; removing it is a tap.
    static let minVolume = 0.1

    /// SwiftData stores a mix as JSON so the column stays a plain blob.
    static func encode(_ mix: [MixSound]) -> Data {
        (try? JSONEncoder().encode(mix)) ?? Data()
    }

    static func decode(_ data: Data) -> [MixSound] {
        (try? JSONDecoder().decode([MixSound].self, from: data)) ?? []
    }

    /// True when both mixes hold the same sounds, whatever their levels.
    static func sameSounds(_ lhs: [MixSound], _ rhs: [MixSound]) -> Bool {
        lhs.count == rhs.count && lhs.allSatisfy { entry in rhs.contains { $0.id == entry.id } }
    }
}
