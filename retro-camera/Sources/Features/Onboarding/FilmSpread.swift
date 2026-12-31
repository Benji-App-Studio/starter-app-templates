import SwiftUI

/// Four prints of our scenes, each in a different film, dropped on the darkroom table.
struct FilmSpread: View {
    private static let prints = [
        (scene: "scene-coast", film: "honey200", angle: -6.0, x: -80.0, y: -98.0),
        (scene: "scene-bike", film: "tidewater400", angle: 5.0, x: 80.0, y: -90.0),
        (scene: "scene-party", film: "pocketflash", angle: 4.0, x: -80.0, y: 100.0),
        (scene: "scene-window", film: "faded98", angle: -5.0, x: 80.0, y: 108.0),
    ]

    static let pictures = prints.map {
        SamplePicture(name: $0.scene, recipe: EditRecipe(presetID: $0.film, crop: .square), maxPixel: SnapPrint.pixels)
    }

    var body: some View {
        ZStack {
            // Four prints in a loose two by two, far enough apart that no caption is covered.
            ForEach(Self.prints, id: \.scene) { item in
                SnapPrint(scene: item.scene, recipe: EditRecipe(presetID: item.film, crop: .square),
                          caption: FilmCatalog.preset(item.film).name, width: 140)
                    .rotationEffect(.degrees(item.angle))
                    .offset(x: item.x, y: item.y)
            }
            Sticker(kind: .star, width: 50, angle: 12)
                .offset(x: 140, y: -186)
            Sticker(kind: .tapeCream, width: 70, angle: -28)
                .offset(x: -132, y: 6)
        }
    }
}
