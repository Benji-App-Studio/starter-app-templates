import Foundation

/// Questions and answers under Me › Support and Help.
enum SupportConfig {
    struct Topic: Identifiable, Hashable, Sendable {
        var id: String { question }
        let question: String
        let answer: String
    }

    static let topics: [Topic] = [
        Topic(question: "How do I cancel my subscription?",
              answer: "Open Me › Settings › Manage subscription. That shows Apple's own page, where you can cancel at any time. You keep access until the end of the paid period."),
        Topic(question: "My subscription is not active. What can I do?",
              answer: "Open Me › Settings and tap Restore purchases. Make sure you are signed in with the Apple ID that bought it."),
        Topic(question: "How do I change my personal programme?",
              answer: "Open Me › Training Goals and change your goal or your focus areas. The week on the Exercise tab reorders itself around them."),
        Topic(question: "How do I earn points?",
              answer: "Finish a routine, log the skin diary, take a progress photo, set a training reminder or check in on the Me tab. Points and badges are a way to see your own consistency; they are not spent on anything."),
        Topic(question: "How do I train?",
              answer: "Pick a routine and tap Start Training. Follow the picture, and tap the name of a move to read its steps. Use pause whenever you need it."),
        Topic(question: "Where are my photos kept?",
              answer: "Progress photos stay inside this app on your phone. They are not uploaded and they are not added to your photo library."),
        Topic(question: "How do I delete a photo?",
              answer: "Open the Today tab, pick the day, tap the photo and choose Remove photo. Me › Settings › Delete all data removes every photo at once."),
    ]
}
