import Foundation

/// A stand-in for the microphone so the dial can be checked where there is nothing to tune, such
/// as the Simulator. It synthesises a plucked string (a fundamental with decaying harmonics and a
/// little noise) that starts off pitch and glides into tune, like a peg being turned, and feeds
/// each window through the same `PitchDetector` the microphone uses. Debug builds only offer it.
final class TestToneSource {
    private var task: Task<Void, Never>?

    var isPlaying: Bool { task != nil }

    /// Plucks `frequency`, starting `detuneCents` away and settling on pitch over a few seconds.
    func pluck(frequency: Double, detuneCents: Double, onReading: @escaping @MainActor (PitchDetector.Reading?) -> Void) {
        stop()
        task = Task.detached(priority: .userInitiated) {
            let sampleRate = 44_100.0
            let frame = 4096
            let hop = 0.08
            let duration = 5.0
            var time = 0.0
            var phase = 0.0
            while time < duration, !Task.isCancelled {
                // Hold off pitch for a moment, then ease in, then sit on pitch.
                let progress = min(1, max(0, (time - 0.8) / 2.4))
                let eased = progress * progress * (3 - 2 * progress)
                let cents = detuneCents * (1 - eased)
                let pitch = frequency * pow(2, cents / 1200)
                let amplitude = 0.6 * exp(-time / 3.5)
                var samples = [Float](repeating: 0, count: frame)
                for index in 0..<frame {
                    let angle = phase + 2 * Double.pi * pitch * Double(index) / sampleRate
                    var value = sin(angle) + 0.45 * sin(2 * angle) + 0.2 * sin(3 * angle) + 0.08 * sin(4 * angle)
                    value += Double.random(in: -0.02...0.02)
                    samples[index] = Float(value * amplitude)
                }
                phase += 2 * Double.pi * pitch * hop
                let reading = PitchDetector.detect(samples, sampleRate: sampleRate)
                await MainActor.run { onReading(reading) }
                try? await Task.sleep(for: .seconds(hop))
                time += hop
            }
            await MainActor.run { onReading(nil) }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}
