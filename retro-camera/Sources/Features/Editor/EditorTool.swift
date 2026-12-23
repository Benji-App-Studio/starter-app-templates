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
}
