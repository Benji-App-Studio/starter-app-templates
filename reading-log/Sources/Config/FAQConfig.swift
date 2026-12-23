import Foundation

/// The questions on the F.A.Q screen. All answers describe the app as shipped.
nonisolated enum FAQConfig {
    static let items: [(question: String, answer: String)] = [
        ("What is \(AppConfig.name)?",
         "\(AppConfig.name) is a reading tracker. You add the books you read, time your reading sessions and see your progress, goals and streaks."),
        ("Can I read books in \(AppConfig.name)?",
         "No. You read your own books, on paper, on an e-reader or as audio, and use the app to keep track."),
        ("Does it work with audiobooks and e-books?",
         "Yes. Pick the format when you add a book, and track progress in pages or as a percentage."),
        ("Where is my data stored?",
         "On your phone only. There is no account and nothing is uploaded. Deleting the app deletes its data."),
        ("How do I add a book?",
         "Tap + on My Books and type the title, author and number of pages. You can add a photo of the cover from your photo library."),
        ("What are leaves for?",
         "You earn a leaf for every minute you read with the timer, plus more for achievements. Spend them in the Store on colour looks, a streak freeze or an extra book slot."),
        ("How do I manage my subscription?",
         "Open More, then Settings, then Manage subscription. Subscriptions are handled by Apple and can be cancelled there at any time."),
    ]
}
