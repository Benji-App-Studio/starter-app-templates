import Foundation

/// The onboarding copy and the three quiz questions. Five steps, in this order: welcome, artwork,
/// palettes, brushes, then a short "preparing" page before the paywall. Every question is
/// multi-select; answers are stored in `AppModel.answers` under the ids below and change what the
/// app shows (suggested pages, the palette under the canvas, the order of the brush list).
enum OnboardingConfig {
    static let artQuestionID = "art"
    static let paletteQuestionID = "palettes"
    static let brushQuestionID = "brushes"

    static let tagline = "color at your own pace"
    static let welcomeTitle = "Welcome to the colorful world of \(AppConfig.name)."
    static let welcomeBody = "Your coloring journey starts here. We would like to ask a few quick questions so the app opens on the pages, palettes and brushes you like."

    static let artTitle = "What types of artwork do you enjoy coloring?"
    /// The collections offered, in order. Each card shows the collection's painted cover.
    static let artOptions = LibraryConfig.collections.map(\.id)

    static let paletteTitle = "Which are your favorite color palettes?"
    static let paletteOptions = PaletteConfig.quizIDs

    static let brushTitle = "Which of these premium brushes are you most excited to try?"
    static let brushOptions = BrushKind.premium

    static let loaderTitle = "Thank you. Just a moment while we prepare your coloring experience."
    /// What the preparing page says while it works, in order.
    static let loaderLines = ["Setting out your pages", "Mixing your palettes", "Laying out your brushes"]
}
