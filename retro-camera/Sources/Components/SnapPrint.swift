import SwiftUI

/// A square instant print: the photo on cream paper with a wide foot and a caption written in it.
/// A drawn object of fixed size, so its caption does not follow Dynamic Type.
struct SnapPrint: View {
    let scene: String
    let recipe: EditRecipe
    var caption: String?
    let width: CGFloat
    /// 0 is blank paper, 1 the finished picture.
    var development = 1.0

    static let pixels: CGFloat = 600

    var body: some View {
        let inset = (width * 0.06).rounded()
        VStack(spacing: 0) {
            ScenePhoto(name: scene, recipe: recipe, maxPixel: Self.pixels)
                .frame(width: width - inset * 2, height: width - inset * 2)
                .background(Theme.raised)
                .modifier(Developing(progress: development))
            Text(caption ?? " ")
                .font(.system(size: width * 0.085, weight: .medium, design: .serif).italic())
                .foregroundStyle(Theme.Darkroom.paperInk)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, inset)
                .frame(maxWidth: .infinity)
                .frame(height: (width * 0.22).rounded())
        }
        .padding([.horizontal, .top], inset)
        .frame(width: width)
        // The shadow belongs to the paper; on the whole print the photo would cast one onto it too.
        .background {
            Rectangle()
                .fill(Theme.Darkroom.paper)
                .shadow(color: .black.opacity(0.3), radius: 10, y: 6)
        }
        .accessibilityHidden(true)
    }
}
