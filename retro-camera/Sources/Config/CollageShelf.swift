import Foundation

/// A shelf of collage sheets: a mood, its paper, its sample photos and the caption written on it.
struct CollageShelf: Identifiable {
    let id: String
    let title: String
    let paper: CollagePaper
    let filmID: String
    let caption: String
    let scenes: [String]
    let layouts: [CollageLayout]

    static let all: [CollageShelf] = [
        CollageShelf(id: "everyday", title: "Everyday", paper: .cream, filmID: "honey200", caption: "Sunday, slowly",
                     scenes: ["scene-window", "scene-coast", "scene-picnic", "scene-bike"], layouts: [.trio, .pair, .grid]),
        CollageShelf(id: "night", title: "Night out", paper: .ink, filmID: "pocketflash", caption: "Late again",
                     scenes: ["scene-party", "sample-tram", "scene-rooftop", "sample-car"], layouts: [.booth, .feature, .grid]),
        CollageShelf(id: "postcards", title: "Postcards", paper: .sky, filmID: "peach160", caption: "Wish you were here",
                     scenes: ["scene-coast", "sample-seaside", "sample-beach", "scene-picnic"], layouts: [.feature, .pair, .trio]),
    ]
}
