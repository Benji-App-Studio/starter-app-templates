import Foundation

/// The bundled library, in the order the mixer grid shows it.
enum SoundLibrary {
    static let all: [Sound] = [
        Sound(id: .rain, name: "Rain", symbol: "cloud.rain.fill", hue: 0x6D8CFF),
        Sound(id: .ocean, name: "Ocean", symbol: "water.waves", hue: 0x4FC3C7),
        Sound(id: .wind, name: "Wind", symbol: "wind", hue: 0x9AA7D9),
        Sound(id: .whiteNoise, name: "White noise", symbol: "waveform", hue: 0xB9B3E6),
        Sound(id: .pinkNoise, name: "Pink noise", symbol: "waveform.path", hue: 0xE3A3D2),
        Sound(id: .brownNoise, name: "Brown noise", symbol: "mountain.2.fill", hue: 0xC98A5A),
        Sound(id: .fan, name: "Fan", symbol: "fan.fill", hue: 0x8FA3B8),
        Sound(id: .lowDrone, name: "Low drone", symbol: "tuningfork", hue: 0x8A7CFF),
    ]

    static func sound(_ id: SoundID) -> Sound {
        guard let sound = all.first(where: { $0.id == id }) else {
            fatalError("Every SoundID has an entry in SoundLibrary.all")
        }
        return sound
    }

    /// "Rain + Brown noise", the way a mix is referred to everywhere. Names follow library order.
    static func describe(_ mix: [MixSound]) -> String {
        let names = all.filter { sound in mix.contains { $0.id == sound.id } }.map(\.name)
        switch names.count {
        case 0: return "No sounds"
        case 1, 2: return names.joined(separator: " + ")
        case 3: return "\(names[0]), \(names[1]) + \(names[2])"
        default: return "\(names[0]), \(names[1]) + \(names.count - 2) more"
        }
    }

    /// "Rain, Brown noise", every sound in the order it was added. Used under a mix's name.
    static func list(_ mix: [MixSound]) -> String {
        mix.map { sound($0.id).name }.joined(separator: ", ")
    }
}
