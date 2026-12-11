import Foundation

/// The seven onboarding steps, in the reference's order: four that show what the app does, then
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
        case .tryFilm: "That warm film look"
        case .tryFrame: "Give it a print border"
        case .tryPocket: "The throwaway camera feel"
        }
    }

    var line: String {
        switch self {
        case .simple: "Twelve films, light leaks, dust and print borders. Everything stays on your phone."
        case .films: "Warm, cool, faded or black and white. Each one is tuned by hand."
        case .cameras: "Pick a camera, press the shutter. The film develops the moment you shoot."
        case .collage: "Drop photos into a template, add a paper colour and a line of text."
        case .tryFilm: "This is the photo as it came out of the phone."
        case .tryFrame: "Square crop, cream border, room to write underneath."
        case .tryPocket: "Hard flash, punchy colour, a little grain."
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
        case .tryFilm: "Same photo, warmer skin and soft gold light. Hold the photo to compare."
        case .tryFrame: "Every camera has its own border. You can change it in the editor."
        case .tryPocket: "Your roll is empty and waiting."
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

    var sample: String {
        switch self {
        case .tryFilm: "sample-car"
        case .tryFrame: "sample-dog"
        case .tryPocket: "sample-tram"
        default: "sample-seaside"
        }
    }

    var recipe: EditRecipe {
        switch self {
        case .tryFrame: EditRecipe(presetID: "milkglass", frame: .instant, crop: .square)
        case .tryPocket: EditRecipe(presetID: "pocketflash", crop: .fourFive)
        default: EditRecipe(presetID: "honey200", crop: .fourFive)
        }
    }

    /// The untouched photo in the same shape, so before and after line up.
    var beforeRecipe: EditRecipe {
        EditRecipe(presetID: FilmCatalog.original.id, crop: recipe.crop)
    }
}
