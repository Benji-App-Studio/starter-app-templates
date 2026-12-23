import Foundation

struct OnboardingSlide: Identifiable, Hashable {
    let id: String
    let title: String
    let lead: String
    let body: String
    /// Asset name of the illustration. Nil for the closing slide, which shows `points` instead.
    var image: String?
    var points: [OnboardingPoint] = []
}

struct OnboardingPoint: Identifiable, Hashable {
    var id: String { text }
    let symbol: String
    let text: String
}

/// The four onboarding slides. Edit the copy here; the last slide's button finishes onboarding.
enum OnboardingConfig {
    static let slides: [OnboardingSlide] = [
        OnboardingSlide(
            id: "sketch",
            title: "Sketch with confidence",
            lead: "Get past the blank page.",
            body: "Tools tuned to feel like real paper make it easy to sketch, paint, draw and map out ideas.",
            image: "onboarding-tools"
        ),
        OnboardingSlide(
            id: "hands",
            title: "Think with your hands",
            lead: "A few gestures do it all.",
            body: "Pinch to zoom, swipe the page edge to turn it, and tap with two fingers to undo.",
            image: "onboarding-ideas"
        ),
        OnboardingSlide(
            id: "collage",
            title: "Make a quick collage",
            lead: "Cut and compose photos.",
            body: "Drop several photos onto one page, move and size them, then draw right over the top.",
            image: "onboarding-collage"
        ),
        OnboardingSlide(
            id: "yours",
            title: "Everything stays with you",
            lead: "No account. No uploads.",
            body: "Your journals live on this phone. Share a page only when you want to.",
            points: [
                OnboardingPoint(symbol: "iphone", text: "Saved on your phone"),
                OnboardingPoint(symbol: "square.and.arrow.up", text: "Share pages as images or PDFs"),
                OnboardingPoint(symbol: "sun.max", text: "Daily prompts and lessons built in"),
            ]
        ),
    ]
}
