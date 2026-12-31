import SwiftUI

/// A crop drawn as the shape it makes. The photo's own shape is a dashed outline.
struct CropShape: View {
    let ratio: CropRatio

    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .strokeBorder(style: StrokeStyle(lineWidth: 1.75, dash: ratio == .original ? [4, 3] : []))
            .aspectRatio(ratio.aspect ?? 0.8, contentMode: .fit)
            .frame(width: 28, height: 28)
    }
}
