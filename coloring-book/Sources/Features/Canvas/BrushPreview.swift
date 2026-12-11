import SwiftUI

/// A sample stroke of a brush, painted by the same code the canvas uses.
struct BrushPreview: View {
    let kind: BrushKind
    var paint = Paint(hex: 0xE4572E)

    var body: some View {
        Theme.paper
            .overlay {
                if let image = BrushSamples.image(kind: kind, paint: paint) {
                    Image(decorative: image, scale: 2)
                        .resizable()
                        .scaledToFit()
                }
            }
            .accessibilityHidden(true)
    }
}
