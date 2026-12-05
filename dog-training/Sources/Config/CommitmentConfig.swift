import Foundation

/// The five pledges after the welcome course, each answered "I do".
enum CommitmentConfig {
    static let pledges: [LessonPage] = [
        LessonPage(title: "Put frustration aside", text: "Training has slow days. When it's not working, take a break and try an easier step later.", pose: .relax),
        LessonPage(title: "Be committed", text: "A few minutes most days beats one long session a week.", pose: .sit),
        LessonPage(title: "Be consistent", text: "Everyone at home uses the same words and the same rules.", pose: .stay),
        LessonPage(title: "Do things you both love", text: "Mix training with play, sniffing and quiet time together.", pose: .fetch),
        LessonPage(title: "Put welfare first", text: "Rewards, not punishment. Your dog's comfort and happiness come first.", pose: .celebrate),
    ]
}
