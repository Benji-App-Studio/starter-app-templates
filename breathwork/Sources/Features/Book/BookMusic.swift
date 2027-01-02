import AVFoundation
import Observation

/// Plays a page of the book: a bar runs over the days and each hole it meets sounds its note.
@Observable
final class BookMusic {
    /// The page that plays, and when it began.
    private(set) var week: Date?
    private(set) var startedAt: Date?
    @ObservationIgnored private var run: Task<Void, Never>?
    @ObservationIgnored private var notes: [Category: AVAudioPlayer] = [:]
    /// Seconds for one day.
    static let day = 0.62
    static let length = day * 7

    /// Where the bar is, 0 to 1.
    func progress(at date: Date) -> Double {
        guard let startedAt else { return 0 }
        return min(1, max(0, date.timeIntervalSince(startedAt) / Self.length))
    }

    func play(_ page: BookWeek) {
        stop()
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for kind in Set(page.holes.map(\.kind)) { _ = note(kind) }
        week = page.id
        startedAt = .now
        run = Task { [weak self] in
            var last = 0.0
            for hole in page.holes.sorted(by: { Self.time($0) < Self.time($1) }) {
                let time = Self.time(hole)
                try? await Task.sleep(for: .seconds(time - last))
                guard !Task.isCancelled else { return }
                last = time
                self?.sound(hole.kind)
            }
            try? await Task.sleep(for: .seconds(Self.length - last))
            guard !Task.isCancelled else { return }
            self?.week = nil
            self?.startedAt = nil
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            self?.release()
        }
    }

    func stop() {
        guard run != nil else { return }
        run?.cancel()
        run = nil
        week = nil
        startedAt = nil
        notes.values.forEach { $0.stop() }
        release()
    }

    /// Sessions of one kind and day are heard one after the other.
    private static func time(_ hole: BookHole) -> Double {
        (Double(hole.day) + 0.1 + Double(hole.place) * 0.28) * day
    }

    private func sound(_ kind: Category) {
        guard let note = note(kind) else { return }
        note.currentTime = 0
        note.volume = 0.8
        note.play()
    }

    private func note(_ kind: Category) -> AVAudioPlayer? {
        if let note = notes[kind] { return note }
        guard let url = Bundle.main.url(forResource: "note-\(kind.rawValue)", withExtension: "m4a"),
              let note = try? AVAudioPlayer(contentsOf: url) else { return nil }
        note.prepareToPlay()
        notes[kind] = note
        return note
    }

    private func release() {
        run = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }
}
