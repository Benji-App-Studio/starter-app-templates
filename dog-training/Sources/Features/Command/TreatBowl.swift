import SwiftUI

/// Biscuit's bowl on the stage. Each new treat flies in from the "Got it!" button in an arc, turning over,
/// and lands on the heap.
struct TreatBowl: View {
    let treats: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The treats that have landed.
    @State private var landed = 0
    @State private var flying: [Flight] = []
    @State private var tilt = 0.0

    private struct Flight: Identifiable {
        let id: Int
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach(0..<min(landed, Self.heap.count), id: \.self) { index in
                Image("prop-treat")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30)
                    .rotationEffect(.degrees(Self.heap[index].angle))
                    .offset(x: Self.heap[index].x, y: Self.heap[index].y)
                    .transition(.identity)
            }
            Image("prop-bowl")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.bowl)
                .rotationEffect(.degrees(tilt), anchor: .bottom)
        }
        .overlay(alignment: .bottom) {
            ForEach(flying) { flight in
                FlyingTreat { land(flight) }
                    .transition(.identity)
            }
        }
        .frame(width: Theme.Size.bowl, height: Theme.Size.bowl)
        .onAppear { landed = treats }
        .onChange(of: treats) { _, new in
            if reduceMotion { landed = new } else { flying.append(Flight(id: new)) }
        }
        .accessibilityHidden(true)
    }

    private func land(_ flight: Flight) {
        flying.removeAll { $0.id == flight.id }
        landed += 1
        withAnimation(Motion.hop) { tilt = landed.isMultiple(of: 2) ? 5 : -5 } completion: {
            withAnimation(Motion.quick) { tilt = 0 }
        }
    }

    private static let heap: [(x: CGFloat, y: CGFloat, angle: Double)] = [
        (-14, -36, -20), (12, -37, 24), (-1, -44, 4), (-20, -46, 38), (18, -48, -34), (2, -54, 12), (-10, -58, -28), (11, -62, 30),
    ]
}

/// One treat on its way: up from the button under the stage, over the rim and down into the bowl.
private struct FlyingTreat: View {
    let onLanded: () -> Void
    @State private var progress = 0.0

    var body: some View {
        Image("prop-treat")
            .resizable()
            .scaledToFit()
            .frame(width: 34)
            .modifier(TossArc(progress: progress))
            .onAppear {
                withAnimation(Motion.toss) { progress = 1 } completion: { onLanded() }
            }
    }
}

private struct TossArc: ViewModifier, Animatable {
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        // From the button, over a point high above the bowl, into it.
        let from = CGPoint(x: -20, y: 300), over = CGPoint(x: -70, y: -330), to = CGPoint(x: 0, y: -44)
        let rest = 1 - progress
        content
            .rotationEffect(.degrees(-420 * rest))
            .offset(x: rest * rest * from.x + 2 * rest * progress * over.x + progress * progress * to.x,
                    y: rest * rest * from.y + 2 * rest * progress * over.y + progress * progress * to.y)
    }
}
