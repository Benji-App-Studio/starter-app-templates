import SwiftUI

/// A piece of cloth with its weave and hem. Used on the line, in the basket and on the shelf.
struct Cloth<Outline: Shape>: View {
    let color: TaskColor
    let shape: Outline
    var hem: CGFloat = 7

    var body: some View {
        shape
            .fill(color.cloth.shadow(.drop(color: Theme.clothShadow, radius: 5, y: 4)))
            .overlay {
                Canvas { context, size in
                    color.weave.draw(in: &context, size: size, color: color.thread)
                    // The cloth is a touch darker where it folds under the pegs.
                    context.fill(Path(CGRect(origin: .zero, size: size)),
                                 with: .linearGradient(Gradient(colors: [.black.opacity(0.07), .clear]),
                                                       startPoint: .zero, endPoint: CGPoint(x: 0, y: 34)))
                }
                .mask(shape)
            }
            .overlay {
                // The hem: a band of thread and a stitched line that follow the lower edge.
                shape.fill(color.thread.opacity(0.8))
                    .overlay { shape.offset(y: -hem).blendMode(.destinationOut) }
                    .compositingGroup()
                    .mask(alignment: .bottom) { Rectangle().frame(height: hem * 3) }
                shape.stroke(color.thread, style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [4, 4]))
                    .mask(alignment: .bottom) { Rectangle().frame(height: hem * 2).padding(.horizontal, 5) }
                    .offset(y: -hem - 5)
                    .mask(shape)
            }
            .accessibilityHidden(true)
    }
}
