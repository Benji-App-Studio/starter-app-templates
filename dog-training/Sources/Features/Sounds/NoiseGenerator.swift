import Foundation

/// Makes the soothing sounds sample by sample on the audio thread: brown noise, rain (noise with
/// random drops), waves (brown noise under a slow swell), a heartbeat and a pink-ish fan. Only the
/// audio thread touches its state once playback starts.
nonisolated final class NoiseGenerator: @unchecked Sendable {
    private let sound: SoothingSound
    private let sampleRate: Double
    private var brown: Double = 0
    private var pink: (Double, Double, Double) = (0, 0, 0)
    private var drop: Double = 0
    private var time: Double = 0
    private var seed: UInt64 = 0x9E37_79B9_7F4A_7C15

    init(sound: SoothingSound, sampleRate: Double) {
        self.sound = sound
        self.sampleRate = sampleRate
    }

    /// The next sample, roughly between -1 and 1.
    func next() -> Float {
        time += 1 / sampleRate
        let white = random()
        brown = (brown + white * 0.02) * 0.998
        switch sound {
        case .sweetDreams:
            return Float(brown * 3.2)
        case .rain:
            if random() > 0.9994 { drop = 0.6 + random() * 0.3 }
            drop *= 0.9965
            pink.0 = 0.997 * pink.0 + white * 0.03
            return Float(pink.0 * 1.6 + white * 0.05 + white * drop * 0.5)
        case .ocean:
            let swell = 0.35 + 0.65 * pow(sin(time * .pi / 6.5), 2)
            pink.1 = 0.985 * pink.1 + white * 0.05
            return Float((brown * 2.4 + pink.1 * 0.8) * swell)
        case .heartbeat:
            let beat = time.truncatingRemainder(dividingBy: 1.1)
            let lub = beat < 0.14 ? sin(beat * 2 * .pi * 52) * exp(-beat * 26) : 0
            let dubTime = beat - 0.3
            let dub = dubTime > 0 && dubTime < 0.14 ? sin(dubTime * 2 * .pi * 46) * exp(-dubTime * 30) * 0.7 : 0
            return Float((lub + dub) * 0.9 + brown * 0.3)
        case .softFan:
            pink.2 = 0.96 * pink.2 + white * 0.09
            return Float(pink.2 * 0.9 + brown * 1.2)
        }
    }

    /// White noise in -1...1 from a small xorshift generator (no allocation on the audio thread).
    private func random() -> Double {
        seed ^= seed << 13
        seed ^= seed >> 7
        seed ^= seed << 17
        return Double(seed % 2_000_001) / 1_000_000 - 1
    }
}
