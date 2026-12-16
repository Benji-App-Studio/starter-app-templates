import SwiftUI

/// Ebbly's rosette: rotated ellipses that draw in once around a number (breaths after a session,
/// the Breath Score on Progress). The open centre holds the content.
struct BreathBloom<Content: View>: View {
    var size: CGFloat = 220
    var petals = 9
    var lineWidth: CGFloat = 1.4
    @ViewBuilder let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    private let gradient = AngularGradient(
        colors: [Theme.Dusk.coral, Theme.Dusk.peach, Theme.Dusk.lilac, Color(rgb: 0x9C7BFF), Theme.Dusk.coral],
        center: .center)

    var body: some View {
        ZStack {
            ForEach(0..<petals, id: \.self) { index in
                Ellipse()
                    .trim(from: 0, to: reduceMotion ? 1 : drawn)
                    .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .frame(width: size, height: size * 0.58)
                    .rotationEffect(.degrees(Double(index) * 180 / Double(petals)))
            }
            content
                .frame(maxWidth: size * 0.52, maxHeight: size * 0.52)
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(Motion.gated(.smooth(duration: 1.6), reduceMotion: reduceMotion)) { drawn = 1 }
        }
    }
}
