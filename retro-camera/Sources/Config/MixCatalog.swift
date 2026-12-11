import Foundation

/// Mixes that ship with the app, shown in the Mixes tab and the editor. Edit freely. "Contact print"
/// and "Weekend" use only free films and tools, so a free user can save them.
enum MixCatalog {
    struct Curated: Identifiable {
        let id: String
        let name: String
        let line: String
        let sample: String
        let recipe: EditRecipe
    }

    static let all: [Curated] = [
        Curated(id: "summer", name: "Summer roll", line: "Warm film, a light leak, a thin border",
                sample: "sample-car",
                recipe: EditRecipe(presetID: "honey200", light: .leak, lightAmount: 0.55, frame: .border)),
        Curated(id: "night", name: "Night walk", line: "Tungsten film and a glow",
                sample: "sample-tram",
                recipe: EditRecipe(presetID: "nightbus800", light: .flare, lightAmount: 0.5)),
        Curated(id: "shoebox", name: "Shoebox", line: "Faded print with dust, instant border",
                sample: "sample-dog",
                recipe: EditRecipe(presetID: "faded98", light: .dust, lightAmount: 0.7, frame: .instant, crop: .square)),
        Curated(id: "contact", name: "Contact print", line: "Black and white, square, thin border",
                sample: "sample-rooftop",
                recipe: EditRecipe(presetID: "ash400", frame: .border, crop: .square)),
        Curated(id: "weekend", name: "Weekend", line: "Cool film and a white border",
                sample: "sample-window",
                recipe: EditRecipe(presetID: "tidewater400", frame: .border, crop: .fourFive)),
        Curated(id: "postcard", name: "Postcard", line: "Sepia with fine scratches",
                sample: "sample-seaside",
                recipe: EditRecipe(presetID: "sepiapost", light: .scratches, lightAmount: 0.6, frame: .border)),
    ]
}
