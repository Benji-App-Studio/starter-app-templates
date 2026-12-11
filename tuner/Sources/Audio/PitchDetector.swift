import Accelerate
import Foundation

/// The YIN pitch estimator (de Cheveigné & Kawahara, 2002), run on one window of mono samples.
/// The difference function uses vDSP, so a 4096-sample window costs a few milliseconds.
nonisolated enum PitchDetector {
    struct Reading: Sendable {
        let frequency: Double
        /// 0–1: how periodic the window is. Plucked strings read 0.85 and up.
        let clarity: Double
        /// Root-mean-square level of the window, for the input meter and the silence gate.
        let level: Double
    }

    /// Quieter windows than this are treated as silence.
    static let silenceLevel = 0.004
    /// YIN's absolute threshold on the normalised difference.
    static let threshold: Float = 0.15
    static let minFrequency = 27.0
    static let maxFrequency = 1600.0

    static func detect(_ samples: [Float], sampleRate: Double) -> Reading? {
        let count = samples.count
        guard count >= 1024 else { return nil }
        var rms: Float = 0
        vDSP_rmsqv(samples, 1, &rms, vDSP_Length(count))
        guard Double(rms) > silenceLevel else { return nil }

        let window = count / 2
        let tauMin = max(2, Int(sampleRate / maxFrequency))
        let tauMax = min(window - 1, Int(sampleRate / minFrequency))
        guard tauMax > tauMin + 2 else { return nil }

        var difference = [Float](repeating: 0, count: tauMax + 1)
        samples.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            for tau in 1...tauMax {
                var sum: Float = 0
                vDSP_distancesq(base, 1, base + tau, 1, &sum, vDSP_Length(window))
                difference[tau] = sum
            }
        }

        // Cumulative mean normalised difference.
        var normalised = [Float](repeating: 1, count: tauMax + 1)
        var running: Float = 0
        for tau in 1...tauMax {
            running += difference[tau]
            normalised[tau] = running > 0 ? difference[tau] * Float(tau) / running : 1
        }

        var chosen = -1
        var tau = tauMin
        while tau <= tauMax {
            if normalised[tau] < threshold {
                while tau + 1 <= tauMax, normalised[tau + 1] < normalised[tau] { tau += 1 }
                chosen = tau
                break
            }
            tau += 1
        }
        guard chosen > 0 else { return nil }

        let refined = parabolic(normalised, at: chosen)
        let frequency = sampleRate / refined
        guard frequency >= minFrequency, frequency <= maxFrequency else { return nil }
        return Reading(frequency: frequency, clarity: Double(1 - normalised[chosen]), level: Double(rms))
    }

    /// Sub-sample position of the minimum around `index`.
    private static func parabolic(_ values: [Float], at index: Int) -> Double {
        guard index > 0, index < values.count - 1 else { return Double(index) }
        let left = Double(values[index - 1]), centre = Double(values[index]), right = Double(values[index + 1])
        let denominator = left - 2 * centre + right
        guard abs(denominator) > .ulpOfOne else { return Double(index) }
        return Double(index) + 0.5 * (left - right) / denominator
    }
}
