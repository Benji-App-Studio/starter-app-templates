import AVFoundation

/// Listens to the microphone with AVAudioEngine and turns each window into a pitch reading on the
/// tap's own thread. Readings arrive on the main actor. Nothing is recorded or kept.
final class MicrophoneInput {
    private let engine = AVAudioEngine()
    private(set) var isRunning = false

    static var permission: AVAudioApplication.recordPermission {
        AVAudioApplication.shared.recordPermission
    }

    static func requestPermission() async -> Bool {
        await AVAudioApplication.requestRecordPermission()
    }

    func start(onReading: @escaping @MainActor (PitchDetector.Reading?) -> Void) throws {
        guard !isRunning else { return }
        try AudioSessionSetup.activate()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else { throw MicrophoneError.noInput }
        input.installTap(onBus: 0, bufferSize: 2048, format: format,
                         block: Self.makeTap(sampleRate: format.sampleRate, onReading: onReading))
        engine.prepare()
        try engine.start()
        isRunning = true
    }

    func stop() {
        guard isRunning else { return }
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        isRunning = false
    }

    /// Built outside the main actor so the tap block is not main-actor isolated: AVAudioEngine calls
    /// it on its own thread.
    private nonisolated static func makeTap(
        sampleRate: Double,
        onReading: @escaping @MainActor (PitchDetector.Reading?) -> Void
    ) -> AVAudioNodeTapBlock {
        let window = SampleWindow(size: 4096)
        return { buffer, _ in
            guard let channel = buffer.floatChannelData?[0] else { return }
            let samples = window.append(channel, count: Int(buffer.frameLength))
            let reading = PitchDetector.detect(samples, sampleRate: sampleRate)
            Task { @MainActor in onReading(reading) }
        }
    }
}

enum MicrophoneError: Error {
    case noInput
}
