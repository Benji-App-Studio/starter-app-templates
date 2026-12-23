import SwiftData
import UIKit

/// Fills every tab for demos and screenshots: two weeks of entries with a live streak, a folder of
/// affirmations, a bookmark, a vision board of the bundled sample photos, and a challenge with Day 2 open.
enum SampleData {
    static func load(in context: ModelContext, model: AppModel) {
        DataReset.deleteAll(in: context)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        func day(_ offset: Int, hour: Int = 20) -> Date {
            let date = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            return calendar.date(byAdding: .hour, value: hour, to: date) ?? date
        }

        if model.name.trimmingCharacters(in: .whitespaces).isEmpty { model.name = "Maya" }
        if model.focuses.isEmpty { model.focuses = [.myself, .health, .relationships] }

        let entries: [(Int, String, String, [String])] = [
            (0, "What made you smile today?", "My neighbour's dog waited at the gate for me again. Silly, but it made my whole morning.", ["sample-2"]),
            (1, "Who made your day a little easier?", "Sam covered my shift so I could see Mum. I need to bake him something this weekend.", []),
            (2, "What is something small you enjoyed today?", "The first coffee on the balcony before anyone else was awake. Quiet and warm.", ["sample-4"]),
            (3, "What did your body let you do today?", "Walked to work and back. Legs a bit sore but it felt good to move.", []),
            (4, "What is one thing you are looking forward to?", "The weekend trip. I keep looking at the photos of the sea.", ["sample-1", "sample-4"]),
            (6, "Which friend are you grateful for, and why?", "Lena, for listening for an hour without once trying to fix it.", []),
            (7, "What went better than you expected?", "The presentation. I was so nervous and it was fine, people even asked questions.", []),
            (9, "What made your home feel like home today?", "Fresh sheets and the window open. Simple things.", ["sample-6"]),
            (12, "What lesson are you thankful for?", "That rest is not lazy. I slept nine hours and felt like a person again.", []),
        ]
        for (index, item) in entries.enumerated() {
            let entry = JournalEntry(date: day(item.0), prompt: item.1, text: item.2, paper: index % Theme.Pastel.all.count)
            context.insert(entry)
            entry.photos = item.3.enumerated().compactMap { order, name in
                photo(name).map { EntryPhoto(data: $0, order: order) }
            }
        }

        // The free 7-day challenge: Day 1 done yesterday, so Day 2 is open today.
        if let challenge = ChallengeLibrary.all.first(where: \.isFree) {
            let run = ChallengeRun(challengeID: challenge.id, startedAt: day(1, hour: 9))
            run.completions = [day(1, hour: 21)]
            context.insert(run)
            let first = challenge.days[0]
            context.insert(JournalEntry(date: day(1, hour: 21), prompt: first.prompt, text: first.examples.first ?? "",
                                        paper: 3, challengeID: challenge.id, challengeDay: 1))
        }

        let folder = AffirmationFolder(name: "Morning Boost", tint: 4)
        context.insert(folder)
        let lines = ["I am allowed to take up space.", "Today I choose calm over hurry.", "I am proud of how far I have come.", "Good things are on their way to me."]
        folder.items = lines.enumerated().map { index, line in
            let item = FolderAffirmation(text: line, background: Int(Theme.Card.all[index % Theme.Card.all.count]))
            if index == 2 { item.photo = photo("sample-5") }
            return item
        }

        if let card = ZenCard.cards().first {
            context.insert(ZenBookmark(key: card.key, text: card.text, author: card.detail))
        }

        let board = VisionBoard(name: "My Dream Life")
        context.insert(board)
        let sections: [(String, [(String, String)])] = [
            ("Travel", [("sample-1", "A week by the sea"), ("sample-4", "A cabin in the mountains")]),
            ("Home", [("sample-2", "A sunny reading corner"), ("sample-3", "A garden of my own")]),
            ("Health", [("sample-5", "Slow mornings")]),
            ("Friends", [("sample-6", "")]),
        ]
        board.sections = sections.enumerated().map { order, item in
            let section = VisionSection(name: item.0, order: order)
            section.photos = item.1.enumerated().compactMap { index, pair in
                photo(pair.0).map { VisionPhoto(data: $0, caption: pair.1, order: index) }
            }
            return section
        }
        model.currentBoardID = board.boardID
        try? context.save()
    }

    private static func photo(_ name: String) -> Data? {
        UIImage(named: name)?.jpegData(compressionQuality: 0.85)
    }
}
