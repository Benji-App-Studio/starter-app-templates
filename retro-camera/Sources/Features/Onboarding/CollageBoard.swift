import SwiftUI

/// A finished collage on the table, held down with tape, with a star and a stamp beside it.
struct CollageBoard: View {
    static let pictures = ["scene-coast", "scene-picnic", "scene-window"].map {
        SamplePicture(name: $0, recipe: EditRecipe(presetID: "honey200"), maxPixel: 700)
    }

    @State private var images: [Int: UIImage]

    init() {
        let ready = Self.pictures.enumerated().compactMap { index, picture in
            picture.ready.map { (index, UIImage(cgImage: $0.cgImage)) }
        }
        _images = State(initialValue: Dictionary(uniqueKeysWithValues: ready))
    }

    var body: some View {
        let width: CGFloat = 270
        ZStack {
            CollageCanvas(layout: .trio, images: images, paper: .cream, caption: "Summer, mostly",
                          size: CGSize(width: width, height: width / CollageLayout.aspect))
                .background {
                    Rectangle()
                        .fill(CollagePaper.cream.color)
                        .shadow(color: .black.opacity(0.35), radius: 14, y: 8)
                }
                .rotationEffect(.degrees(-3))
            Sticker(kind: .tapeTomato, width: 104, angle: -28)
                .offset(x: -118, y: -160)
            Sticker(kind: .tapeCream, width: 100, angle: 24)
                .offset(x: 120, y: -164)
            Sticker(kind: .stamp, width: 70, angle: -8)
                .offset(x: -128, y: 150)
            Sticker(kind: .star, width: 56, angle: 14)
                .offset(x: 132, y: 160)
        }
        .accessibilityHidden(true)
        .task {
            for (index, picture) in Self.pictures.enumerated() where images[index] == nil {
                images[index] = await picture.make().map { UIImage(cgImage: $0.cgImage) }
            }
        }
    }
}
