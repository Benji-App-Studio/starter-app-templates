enum EditorTool: String, CaseIterable, Identifiable {
    case films, adjust, light, frame, crop, mix

    var id: String { rawValue }

    var title: String {
        switch self {
        case .films: "Films"
        case .adjust: "Adjust"
        case .light: "Light"
        case .frame: "Frame"
        case .crop: "Crop"
        case .mix: "Mix"
        }
    }

    var symbol: String {
        switch self {
        case .films: "camera.filters"
        case .adjust: "slider.horizontal.3"
        case .light: "sun.haze"
        case .frame: "photo.artframe"
        case .crop: "crop"
        case .mix: "square.stack.3d.up"
        }
    }

    var position: Int { Self.allCases.firstIndex(of: self) ?? 0 }

    /// True when the recipe has something from this tool in it.
    func isInUse(_ recipe: EditRecipe) -> Bool {
        switch self {
        case .films: recipe.presetID != FilmCatalog.original.id
        case .adjust: !recipe.adjust.isNeutral
        case .light: recipe.light != .none
        case .frame: recipe.frame != .none
        case .crop: recipe.crop != .original
        case .mix: false
        }
    }
}
