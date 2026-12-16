import Foundation

/// One page of the first screen's carousel: a small icon, a short heading and a character.
struct IntroPage: Identifiable {
    let id: Int
    let icon: String
    let image: String
    let title: String

    static let all = [
        IntroPage(id: 0, icon: "intro-glass", image: "char-pip", title: "Log every drink"),
        IntroPage(id: 1, icon: "intro-juice", image: "char-penguin", title: "Fill up your friend"),
        IntroPage(id: 2, icon: "intro-cheers", image: "pip-jump", title: "Make it a habit"),
    ]
}
