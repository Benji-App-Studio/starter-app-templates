import Foundation

/// The seven onboarding steps, in order: four that show what the app does, then
/// three where the person tries a film, a border and the throwaway look on one of our photos.
/// Edit the copy here; the art for each step lives in `OnboardingArt`.
enum OnboardingStep: Int, CaseIterable, Identifiable {
    case simple, films, cameras, collage, tryFilm, tryFrame, tryPocket

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .simple: "Photo editing, kept simple"
        case .films: "A film for every mood"
        case .cameras: "Shoot, develop, done"
        case .collage: "Collages in a minute"
        case .tryFilm: "That golden-hour film look"
        case .tryFrame: "Give it an instant border"
        case .tryPocket: "The throwaway camera feel"
        }
    }

    var line: String {
        switch self {
        case .simple: "Real film looks in a few taps. Everything stays on your phone."
        case .films: "Warm, cool, faded or black and white. Each one is tuned by hand."
        case .cameras: "Pick a camera and press the shutter. The film develops as you shoot."
        case .collage: "Drop photos into a template, pick a paper and add a line of text."
        case .tryFilm: "This is the photo as it came out of the phone."
        case .tryFrame: "A square crop on cream paper, with room to write underneath."
        case .tryPocket: "Hard flash, punchy colour and a little grain."
        }
    }

    /// The title after the person has tried it.
    var triedTitle: String? {
        switch self {
        case .tryFilm: "That is Honey 200"
        case .tryFrame: "Ready for the fridge door"
        case .tryPocket: "Ready when you are"
        default: nil
        }
    }

    var triedBody: String? {
        switch self {
        case .tryFilm: "Warmer skin and soft gold light. Touch and hold the photo to compare."
        case .tryFrame: "The Instant camera prints with this border. You can put it on any photo in the editor."
        case .tryPocket: "Your roll is empty and waiting for the first frame."
        default: nil
        }
    }

    /// The label of the try button, when this step has one.
    var tryLabel: String? {
        switch self {
        case .tryFilm: "Try Honey 200"
        case .tryFrame: "Try the instant border"
        case .tryPocket: "Try Pocket Flash"
        default: nil
        }
    }

    /// The full-bleed photo behind the step, when it has one (`scene-*` data assets).
    var scene: String? {
        switch self {
        case .simple: "scene-window"
        case .cameras: "scene-bike"
        case .tryFilm: "scene-coast"
        case .tryFrame: "scene-picnic"
        case .tryPocket: "scene-party"
        case .films, .collage: nil
        }
    }

    /// How the scene is developed before the person tries anything.
    var sceneRecipe: EditRecipe {
        switch self {
        case .simple: EditRecipe(presetID: "honey200")
        case .cameras: EditRecipe(presetID: "ash400")
        default: .original
        }
    }

    /// The look the try step applies.
    var triedRecipe: EditRecipe {
        switch self {
        case .tryFrame: EditRecipe(presetID: "milkglass", crop: .square)
        case .tryPocket: EditRecipe(presetID: "pocketflash")
        default: EditRecipe(presetID: "honey200")
        }
    }
}
