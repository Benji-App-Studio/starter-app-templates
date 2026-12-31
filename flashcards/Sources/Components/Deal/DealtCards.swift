import SwiftUI

/// Six big cards that cover the screen, face down. Progress 0 to 1 deals them one after another from
/// below; 1 to 2 sweeps them off to both sides, the last one first.
struct DealtCards: View, Animatable {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    private static let places: [(x: CGFloat, y: CGFloat, angle: Double)] = [
        (0.24, 0.14, -4), (0.76, 0.14, 3), (0.76, 0.5, -3), (0.24, 0.5, 4), (0.24, 0.87, -3), (0.76, 0.87, 5),
    ]

    var body: some View {
        GeometryReader { proxy in
            let screen = proxy.size
            ForEach(Self.places.indices, id: \.self) { index in
                let place = Self.places[index]
                let side: CGFloat = place.x < 0.5 ? -1 : 1
                let start = 1 - dealt(index)
                let end = swept(index)
                CardBack()
                    .frame(width: screen.width * 0.68, height: screen.height * 0.48)
                    .shadow(color: .black.opacity(0.22), radius: 10, y: 4)
                    .rotationEffect(.degrees(place.angle + Double(side) * (start * 40 + end * 26)))
                    .position(x: screen.width * (place.x + side * (start * 0.7 + end * 1.25)),
                              y: screen.height * (place.y + start * 1.15 - end * 0.12))
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    /// Leaves the hand fast and lands softly.
    private func dealt(_ index: Int) -> Double {
        let time = min(1, max(0, (progress - Double(index) * 0.1) / 0.5))
        return 1 - pow(1 - time, 3)
    }

    private func swept(_ index: Int) -> Double {
        let time = min(1, max(0, (progress - 1 - Double(Self.places.count - 1 - index) * 0.09) / 0.55))
        return time * time
    }
}
