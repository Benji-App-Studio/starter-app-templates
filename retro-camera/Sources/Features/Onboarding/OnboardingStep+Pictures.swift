import Foundation

extension OnboardingStep {
    /// Every picture on this step, to make them while the step before is on screen.
    var pictures: [SamplePicture] {
        var list: [SamplePicture] = []
        if let scene {
            list.append(SamplePicture(name: scene, recipe: sceneRecipe, maxPixel: 1400))
            if tryLabel != nil && self != .tryFrame {
                list.append(SamplePicture(name: scene, recipe: triedRecipe, maxPixel: 1400))
            }
        }
        switch self {
        case .films: list += FilmSpread.pictures
        case .cameras: list += ViewfinderCard.pictures
        case .collage: list += CollageBoard.pictures
        case .tryFrame: list.append(SamplePicture(name: "scene-picnic", recipe: triedRecipe, maxPixel: SnapPrint.pixels))
        case .simple, .tryFilm, .tryPocket: break
        }
        return list
    }
}
