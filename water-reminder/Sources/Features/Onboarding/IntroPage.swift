import Foundation

/// One page of the first screen's carousel.
struct IntroPage: Identifiable {
    let id: Int
    let image: String
    let title: String
    let text: String

    static let all = [
        IntroPage(id: 0, image: "pip-wave", title: "Track your intake", text: "Log water and 20 other drinks in a tap. Each one counts by how much it hydrates."),
        IntroPage(id: 1, image: "char-penguin", title: "Fill up your friend", text: "Every sip fills today's character. Reach your goal and they come to life."),
        IntroPage(id: 2, image: "pip-jump", title: "Build a habit", text: "Smart reminders, streaks, challenges and a new character for every goal met."),
    ]
}
