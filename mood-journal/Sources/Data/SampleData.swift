import Foundation
import SwiftData

/// Development only: fills the last ten weeks so the journal, the pixels and the trends have
/// something to show. Existing days are overwritten. Same days, moods, notes and tags as the RN app.
enum SampleData {
    private static let notes: [(score: Int, note: String, kind: NoteKind)] = [
        (5, "Long walk after work, phone in my pocket the whole time.", .free),
        (4, "Mum called just to talk. Nothing was wrong.", .gratitude),
        (3, "Fine. Meetings. Pasta.", .free),
        (2, "Slept four hours and felt it all day.", .free),
        (4, "The first warm evening on the balcony.", .gratitude),
        (1, "Argued and said the thing I always regret.", .free),
        (4, "A quiet morning with coffee and no plans.", .gratitude),
        (3, "Rain all day. Finished the book though.", .free),
        (5, "Ran further than I thought I could.", .free),
        (2, "Money worries again. Wrote them down, felt lighter.", .free),
    ]

    static func load(into context: ModelContext) {
        let today = DayKey.today
        let tags = JournalConfig.tags.map(\.label)
        for back in 0..<70 {
            // Leave a few gaps so the line and the streak look real.
            if back % 11 == 6 || back % 17 == 13 { continue }
            let sample = notes[(back * 7) % notes.count]
            let pair = [tags[(back * 3) % tags.count], tags[(back * 5 + 1) % tags.count]]
            _ = try? context.saveCheckIn(
                day: DayKey.adding(-back, to: today),
                mood: Mood(score: sample.score),
                note: back % 3 == 0 ? "" : sample.note,
                noteKind: sample.kind,
                tags: back % 4 == 0 ? [pair[0]] : pair
            )
        }
    }
}
