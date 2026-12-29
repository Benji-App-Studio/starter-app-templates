import SwiftUI

/// One drawing of the pet, still, breathing or as a loop. The still art stays up until the loop has
/// its first frame, so the pet never blinks out.
struct PetFigure: View {
    let art: String
    let loop: URL?
    let size: CGFloat
    let moves: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false
    @State private var isPlaying = false

    /// Loops are drawn with air around the pet, so ears and arms can leave the still art's square.
    private static let loopScale: CGFloat = 960 / 760

    var body: some View {
        Image(decorative: art)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .offset(y: up ? -Motion.breath : 0)
            .animation(breathes ? Motion.breathe : .default, value: up)
            .opacity(isPlaying && plays ? 0 : 1)
            .overlay {
                if plays, let loop {
                    LoopView(url: loop) { isPlaying = true }
                        .frame(width: size * Self.loopScale, height: size * Self.loopScale)
                        .allowsHitTesting(false)
                }
            }
            .onAppear { up = breathes }
            .onChange(of: breathes) { _, on in up = on }
    }

    private var plays: Bool { loop != nil && !reduceMotion }
    private var breathes: Bool { moves && loop == nil && !reduceMotion }
}
