import SwiftUI

/// The color step's backdrop: loose crayon scribbles in the corners, the way the reference
/// scatters pastel marks around its color dots. The one nearest the dots takes the chosen hue.
struct ColorScribbles: View {
    let color: TaskColor

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            ZStack {
                Theme.background
                Image(decorative: "deco-scribble-blue")
                    .resizable()
                    .scaledToFit()
                    .frame(width: width * 0.42)
                    .rotationEffect(.degrees(-10))
                    .opacity(0.55)
                    .position(x: width * 0.98, y: height * 0.12)
                Image(decorative: "deco-scribble-mint")
                    .resizable()
                    .scaledToFit()
                    .frame(width: width * 0.4)
                    .rotationEffect(.degrees(14))
                    .opacity(0.6)
                    .position(x: width * 0.02, y: height * 0.38)
                Image(decorative: "deco-scribble-coral")
                    .resizable()
                    .scaledToFit()
                    .frame(width: width * 0.46)
                    .grayscale(1)
                    .brightness(0.3)
                    .colorMultiply(color.color)
                    .rotationEffect(.degrees(-24))
                    .opacity(0.45)
                    .position(x: width * 0.94, y: height * 0.66)
                    .animation(Motion.step, value: color)
            }
        }
        .accessibilityHidden(true)
    }
}
