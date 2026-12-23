import Foundation

/// The film strip's shelves, in order. Every film in `FilmCatalog.all` belongs to one; edit freely.
enum FilmShelf: String, CaseIterable, Identifiable {
    case warm, cool, flash, faded, mono

    var id: String { rawValue }

    var title: String {
        switch self {
        case .warm: "Warm"
        case .cool: "Cool"
        case .flash: "Flash and night"
        case .faded: "Faded"
        case .mono: "Black and white"
        }
    }

    var filmIDs: [String] {
        switch self {
        case .warm: ["honey200", "peach160", "dusk50"]
        case .cool: ["tidewater400", "mint125"]
        case .flash: ["pocketflash", "nightbus800", "crossroad100"]
        case .faded: ["milkglass", "faded98"]
        case .mono: ["ash400", "sepiapost"]
        }
    }

    var films: [FilmPreset] { filmIDs.map(FilmCatalog.preset) }

    static func shelf(of filmID: String) -> FilmShelf? {
        allCases.first { $0.filmIDs.contains(filmID) }
    }
}
