import Foundation

/// The four cameras on the camera tab. Each loads a film, a crop and a print border, and is drawn
/// from our own art (`camera-<id>` in the asset catalog).
enum CameraBody: String, CaseIterable, Identifiable {
    case pocket, ranger, instant, twin

    var id: String { rawValue }

    var name: String {
        switch self {
        case .pocket: "Pocket"
        case .ranger: "Ranger"
        case .instant: "Instant"
        case .twin: "Twin"
        }
    }

    var line: String {
        switch self {
        case .pocket: "Throwaway camera, hard light"
        case .ranger: "Street 35mm, warm"
        case .instant: "Instant print, white border"
        case .twin: "Square black and white"
        }
    }

    var imageName: String { "camera-\(rawValue)" }

    var recipe: EditRecipe {
        switch self {
        case .pocket: EditRecipe(presetID: "pocketflash")
        case .ranger: EditRecipe(presetID: "honey200", crop: .threeFour)
        case .instant: EditRecipe(presetID: "milkglass", frame: .instant, crop: .square)
        case .twin: EditRecipe(presetID: "ash400", crop: .square)
        }
    }

    /// The flash is on when this camera is picked up. It can be turned off, or on for the others.
    var usesFlash: Bool { self == .pocket }

    /// Shape of the viewfinder, width over height.
    var viewfinderAspect: CGFloat {
        recipe.crop.aspect ?? 3.0 / 4.0
    }

    var isPro: Bool { recipe.needsPro }
}
