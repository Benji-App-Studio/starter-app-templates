import Foundation

/// The bundled library, in the order the Sounds grid shows it.
enum SoundLibrary {
    /// The most sounds one mix holds, as the mixer's "Sounds (3/10)" counts.
    static let maxPerMix = 10

    static let all: [Sound] = [
        Sound(id: .rain, name: "Rain", category: .water, hue: 0x6D8CFF, isFree: true),
        Sound(id: .heavyRain, name: "Heavy rain", category: .water, hue: 0x5A72D6),
        Sound(id: .rainRoof, name: "Rain on roof", category: .water, hue: 0x7C93C9, isFree: true),
        Sound(id: .thunder, name: "Thunder", category: .water, hue: 0x8A86C9),
        Sound(id: .ocean, name: "Ocean", category: .water, hue: 0x4FC3C7, isFree: true),
        Sound(id: .stream, name: "Stream", category: .water, hue: 0x5BB5D9, isFree: true),
        Sound(id: .waterfall, name: "Waterfall", category: .water, hue: 0x6AA9C9),
        Sound(id: .underwater, name: "Underwater", category: .water, hue: 0x3E8FB0),
        Sound(id: .wind, name: "Wind", category: .nature, hue: 0x9AA7D9, isFree: true),
        Sound(id: .campfire, name: "Campfire", category: .nature, hue: 0xE0955A),
        Sound(id: .crickets, name: "Crickets", category: .nature, hue: 0x8DBE8A),
        Sound(id: .purr, name: "Cat purr", category: .nature, hue: 0xB8A7C9),
        Sound(id: .whiteNoise, name: "White noise", category: .noise, hue: 0xB9B3E6, isFree: true),
        Sound(id: .pinkNoise, name: "Pink noise", category: .noise, hue: 0xE3A3D2, isFree: true),
        Sound(id: .brownNoise, name: "Brown noise", category: .noise, hue: 0xC98A5A, isFree: true),
        Sound(id: .fan, name: "Fan", category: .home, hue: 0x8FA3B8, isFree: true),
        Sound(id: .airplane, name: "Airplane", category: .home, hue: 0x9DB0C7),
        Sound(id: .train, name: "Night train", category: .home, hue: 0xA89A86),
        Sound(id: .clock, name: "Clock", category: .home, hue: 0xC9A97C),
        Sound(id: .hairDryer, name: "Hair dryer", category: .home, hue: 0xA3B6C2),
        Sound(id: .heartbeat, name: "Heartbeat", category: .home, hue: 0xE08A9A),
        Sound(id: .lowDrone, name: "Low drone", category: .tones, hue: 0x8A7CFF, isFree: true),
        Sound(id: .singingBowl, name: "Singing bowl", category: .tones, hue: 0xD9B36A),
        Sound(id: .chimes, name: "Wind chimes", category: .tones, hue: 0xC9C08A),
        Sound(id: .deltaPulse, name: "Delta pulse", category: .tones, hue: 0x7F8FE0),
        Sound(id: .tone528, name: "528 Hz", category: .tones, hue: 0xB79CF0),
        Sound(id: .deepSpace, name: "Deep space", category: .tones, hue: 0x6B63B5),
    ]

    static func sound(_ id: SoundID) -> Sound {
        guard let sound = all.first(where: { $0.id == id }) else {
            fatalError("Every SoundID has an entry in SoundLibrary.all")
        }
        return sound
    }

    static func sounds(in category: SoundCategory) -> [Sound] {
        all.filter { $0.category == category }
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

    /// "3 sounds" under a mix.
    static func count(_ mix: [MixSound]) -> String {
        mix.count == 1 ? "1 sound" : "\(mix.count) sounds"
    }
}
