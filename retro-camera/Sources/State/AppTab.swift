/// The tabs, in their order on the bar.
enum AppTab: Int, CaseIterable, Identifiable {
    case roll, collage, camera, mixes, films

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .roll: "Roll"
        case .collage: "Collage"
        case .camera: "Camera"
        case .mixes: "Mixes"
        case .films: "Films"
        }
    }

    var symbol: String {
        switch self {
        case .roll: "photo.stack.fill"
        case .collage: "square.grid.2x2.fill"
        case .camera: "camera.aperture"
        case .mixes: "slider.horizontal.3"
        case .films: "film.fill"
        }
    }
}
