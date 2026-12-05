import AVFoundation
import Observation

/// Plays one soothing sound at a time through an audio engine, with an optional sleep timer that
/// fades it out. Keeps playing with the screen locked; the mini player sits above the tab bar.
@Observable
final class SoundPlayer {
    private(set) var current: SoothingSound?
    private(set) var isPlaying = false
    /// When the sleep timer stops the sound, nil when it plays until stopped.
    private(set) var endsAt: Date?

    private let engine = AVAudioEngine()
    private var source: AVAudioSourceNode?
    private var timer: Task<Void, Never>?

    func play(_ sound: SoothingSound) {
        stopEngine()
        let format = engine.outputNode.inputFormat(forBus: 0)
        let generator = NoiseGenerator(sound: sound, sampleRate: format.sampleRate)
        let node = Self.makeSource(generator)
        let mono = AVAudioFormat(standardFormatWithSampleRate: format.sampleRate, channels: 1)
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: mono)
        engine.mainMixerNode.outputVolume = 1
        source = node
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            current = sound
            isPlaying = true
        } catch {
            stopEngine()
            current = nil
        }
    }

    func toggle() {
        guard let current else { return }
        if isPlaying {
            engine.pause()
            isPlaying = false
        } else if (try? engine.start()) != nil {
            isPlaying = true
        } else {
            play(current)
        }
    }

    func stop() {
        stopEngine()
        current = nil
        endsAt = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Stops the sound after `minutes`, fading over the last few seconds. Nil clears the timer.
    func setTimer(minutes: Int?) {
        timer?.cancel()
        guard let minutes else {
            endsAt = nil
            return
        }
        let end = Date.now.addingTimeInterval(TimeInterval(minutes * 60))
        endsAt = end
        timer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(0, end.timeIntervalSinceNow - 5)))
            guard !Task.isCancelled, let self else { return }
            for step in stride(from: 1.0, through: 0, by: -0.1) {
                self.engine.mainMixerNode.outputVolume = Float(step)
                try? await Task.sleep(for: .milliseconds(500))
                if Task.isCancelled { return }
            }
            self.stop()
        }
    }

    /// Builds the render block outside the main actor: the audio thread calls it, so it must not
    /// inherit the app's default MainActor isolation.
    private nonisolated static func makeSource(_ generator: NoiseGenerator) -> AVAudioSourceNode {
        AVAudioSourceNode { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let sample = generator.next() * 0.5
                for buffer in buffers {
                    buffer.mData?.assumingMemoryBound(to: Float.self)[frame] = sample
                }
            }
            return noErr
        }
    }

    private func stopEngine() {
        timer?.cancel()
        engine.stop()
        if let source {
            engine.detach(source)
        }
        source = nil
        isPlaying = false
    }
}
