import AVFoundation

/// Strums a chord shape so the chord library and the game can play what they show. Each string is
/// a Karplus–Strong plucked string, made into one buffer when tapped. No recordings are bundled.
final class ChordPlayer {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!

    init() {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
    }

    /// Plays the sounding strings low to high with a short strum gap.
    func strum(frequencies: [Double]) {
        guard !frequencies.isEmpty else { return }
        do {
            try AudioSessionSetup.activate()
            if !engine.isRunning { try engine.start() }
        } catch {
            return
        }
        let buffer = Self.render(frequencies: frequencies, sampleRate: format.sampleRate, format: format)
        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: .interrupts)
        player.play()
    }

    func pluck(frequency: Double) {
        strum(frequencies: [frequency])
    }

    private nonisolated static func render(frequencies: [Double], sampleRate: Double, format: AVAudioFormat) -> AVAudioPCMBuffer {
        let length = Int(sampleRate * 2.2)
        let gap = Int(sampleRate * 0.035)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(length))!
        buffer.frameLength = AVAudioFrameCount(length)
        let out = buffer.floatChannelData![0]
        for index in 0..<length { out[index] = 0 }
        let gain = Float(0.5 / sqrt(Double(frequencies.count)))
        for (string, frequency) in frequencies.enumerated() {
            let period = max(2, Int(sampleRate / frequency))
            var line = (0..<period).map { _ in Float.random(in: -1...1) }
            var pointer = 0
            let start = string * gap
            for index in start..<length {
                let next = (pointer + 1) % period
                let value = line[pointer]
                line[pointer] = 0.996 * 0.5 * (line[pointer] + line[next])
                out[index] += value * gain
                pointer = next
            }
        }
        return buffer
    }
}
