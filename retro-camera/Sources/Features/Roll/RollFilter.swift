enum RollFilter: String, CaseIterable, Identifiable {
    case all, photos, collages, favorites

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .photos: "Photos"
        case .collages: "Collages"
        case .favorites: "Loved"
        }
    }

    var emptyLine: String {
        switch self {
        case .all: "Nothing here yet."
        case .photos: "No photos yet. Shoot one with the camera."
        case .collages: "No collages yet. Make one in the Collage tab."
        case .favorites: "Tap the heart on a print to keep it here."
        }
    }
}
