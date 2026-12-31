import SwiftUI

/// The collage sheet at a given size. The same view is shown on screen and rendered to the saved
/// JPEG, so what you see is what you get.
struct CollageCanvas: View {
    let layout: CollageLayout
    let images: [Int: UIImage]
    let paper: CollagePaper
    let caption: String
    let size: CGSize

    var body: some View {
        let slots = layout.slots(in: size)
        ZStack(alignment: .topLeading) {
            paper.color
            ForEach(slots.indices, id: \.self) { index in
                let rect = slots[index]
                // A real container: in a Group the transition's mask would stay behind when the slot is moved.
                ZStack {
                    if let image = images[index] {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .transition(Uncovered())
                    } else {
                        paper.emptySlot
                    }
                }
                .frame(width: rect.width, height: rect.height)
                .clipped()
                .offset(x: rect.minX, y: rect.minY)
            }
            Text(caption)
                .font(.system(size: size.width * 0.05, weight: .medium, design: .serif))
                .italic()
                .foregroundStyle(paper.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: size.width * 0.88, height: size.height * 0.1)
                .offset(x: size.width * 0.06, y: size.height * 0.86)
        }
        .frame(width: size.width, height: size.height)
    }
}
