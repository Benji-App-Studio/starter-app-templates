import Foundation
import Observation

/// One long breath out, timed while a finger rests on the pad.
@Observable
final class LongBreath {
    enum Step { case ready, breatheIn, press, out, done }

    private(set) var step = Step.ready
    private(set) var seconds = 0.0
    /// The finger only touched the pad.
    private(set) var wasShort = false
    @ObservationIgnored private var pressedAt: Double?
    @ObservationIgnored private var turn: Task<Void, Never>?
    static let breathIn = 4.0

    private static var clock: Double { ProcessInfo.processInfo.systemUptime }

    /// Seconds since the finger went down.
    var running: Double { pressedAt.map { Self.clock - $0 } ?? seconds }

    /// Four seconds to fill up, then the pad waits for the finger.
    func begin() {
        turn?.cancel()
        seconds = 0
        wasShort = false
        step = .breatheIn
        turn = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.breathIn))
            guard !Task.isCancelled, self?.step == .breatheIn else { return }
            self?.step = .press
        }
    }

    func press() {
        guard step == .press else { return }
        pressedAt = Self.clock
        step = .out
    }

    func release() {
        guard step == .out else { return }
        seconds = running
        pressedAt = nil
        wasShort = seconds < 1
        step = wasShort ? .press : .done
    }

    /// The finger was taken away by a call or by leaving the app: that is not a breath out.
    func interrupt() {
        guard step == .out else { return }
        pressedAt = nil
        seconds = 0
        step = .press
    }

    func reset() {
        turn?.cancel()
        pressedAt = nil
        seconds = 0
        wasShort = false
        step = .ready
    }
}
