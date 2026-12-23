import SwiftUI

/// The page as a stack of pictures. The line work is drawn as a color cut out by the ink mask, so
/// the outline can be any color and the paint always sits underneath it.
struct PageLayers: View {
    let engine: CanvasEngine

    var body: some View {
        ZStack {
            Theme.paper
            if let paint = engine.paintImage {
                Image(decorative: paint, scale: 1)
                    .resizable()
                    .interpolation(.high)
            }
            if let stroke = engine.strokeImage {
                Image(decorative: stroke, scale: 1)
                    .resizable()
                    .interpolation(.medium)
                    .opacity(engine.strokeOpacity)
            }
            engine.outline.color
                .mask {
                    Image(decorative: engine.ink.maskImage, scale: 1)
                        .resizable()
                        .interpolation(.high)
                        .luminanceToAlpha()
                }
        }
        .compositingGroup()
    }
}
