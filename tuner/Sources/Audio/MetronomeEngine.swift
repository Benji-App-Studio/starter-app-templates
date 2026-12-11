import AVFoundation
import Observation

/// The metronome the Tools tab drives: tempo, time signature, subdivision, accent and volume, plus
/// tap tempo. Sound comes from `MetronomeClock`; this class mirrors the beat for the screen.
@Observable
final class MetronomeEngine {
    var settings = MetronomeClock.Settings() {
        didSet { clock.update(settings) }
    }
    private(set) var isRunning = false
    /// The beat in the bar that is sounding, 0-based.
    private(set) var beatInBar = 0
    /// Counts every beat, so a view can react to each one even when the bar repeats.
    private(set) var beatCount = 0
    private(set) var startError: String?

    static let bpmRange: ClosedRange<Double> = 30...260
    static let timeSignatures = [2, 3, 4, 5, 6, 7]
    static let subdivisions = [1, 2, 3, 4]

    private let engine = AVAudioEngine()
    private let clock: MetronomeClock
    private var poller: Task<Void, Never>?
    private var taps: [Date] = []

    init() {
        let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        clock = MetronomeClock(sampleRate: format.sampleRate)
        let source = AVAudioSourceNode(format: format, renderBlock: Self.makeRender(clock: clock))
        engine.attach(source)
        engine.connect(source, to: engine.mainMixerNode, format: format)
    }

    func toggle() {
        isRunning ? stop() : start()
    }

    func start() {
        do {
            try AudioSessionSetup.activate()
            if !engine.isRunning { try engine.start() }
        } catch {
            startError = "The metronome could not start the speaker."
            return
        }
        clock.update(settings)
        clock.start()
        isRunning = true
        beatInBar = 0
        poller = Task { [weak self] in
            var lastBeat = -1
            while !Task.isCancelled {
                guard let self else { return }
                let position = clock.position
                if position.isRunning, position.beat != lastBeat {
                    lastBeat = position.beat
                    beatInBar = position.beat % max(1, settings.beatsPerBar)
                    beatCount += 1
                }
                try? await Task.sleep(for: .milliseconds(8))
            }
        }
    }

    func stop() {
        clock.stop()
        poller?.cancel()
        poller = nil
        isRunning = false
        beatInBar = 0
        engine.pause()
    }

    func nudge(by step: Double) {
        settings.bpm = (settings.bpm + step).clamped(to: Self.bpmRange)
    }

    /// Sets the tempo from the gaps between the last few taps.
    func tap(at date: Date = .now) {
        taps = taps.filter { date.timeIntervalSince($0) < 3 } + [date]
        guard taps.count >= 2 else { return }
        let gaps = zip(taps.dropFirst(), taps).map { $0.timeIntervalSince($1) }
        let average = gaps.reduce(0, +) / Double(gaps.count)
        guard average > 0 else { return }
        settings.bpm = (60 / average).rounded().clamped(to: Self.bpmRange)
    }

    /// The Italian tempo word for the current speed, as printed on paper metronomes.
    var tempoName: String {
        switch settings.bpm {
        case ..<60: "Largo"
        case ..<76: "Adagio"
        case ..<108: "Andante"
        case ..<120: "Moderato"
        case ..<168: "Allegro"
        case ..<200: "Presto"
        default: "Prestissimo"
        }
    }

    private nonisolated static func makeRender(clock: MetronomeClock) -> AVAudioSourceNodeRenderBlock {
        { _, _, frameCount, audioBufferList in
            clock.render(frames: Int(frameCount), into: UnsafeMutableAudioBufferListPointer(audioBufferList))
            return noErr
        }
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
