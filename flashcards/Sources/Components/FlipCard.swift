import SwiftUI

/// A card with two faces that turns over like paper: it lifts off the table, shows its cut edge half
/// way, and lands on the other side. Under Reduce Motion the faces change with a short fade.
struct FlipCard<Front: View, Back: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let flipped: Bool
    @ViewBuilder var front: Front
    @ViewBuilder var back: Back

    var body: some View {
        Group {
            if reduceMotion {
                ZStack {
                    front.opacity(flipped ? 0 : 1).accessibilityHidden(flipped)
                    back.opacity(flipped ? 1 : 0).accessibilityHidden(!flipped)
                }
                .animation(Motion.fade, value: flipped)
            } else {
                TurningCard(angle: flipped ? 180 : 0, front: front, back: back)
                    .animation(Motion.turn, value: flipped)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

/// The card at one angle of its turn. Only the face that looks at you is drawn.
private struct TurningCard<Front: View, Back: View>: View, Animatable {
    var angle: Double
    let front: Front
    let back: Back

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    var body: some View {
        let showsBack = angle > 90
        let lift = sin(angle * .pi / 180)
        ZStack {
            front
                .opacity(showsBack ? 0 : 1)
                .accessibilityHidden(showsBack)
                .allowsHitTesting(!showsBack)
            back
                .scaleEffect(x: -1)
                .opacity(showsBack ? 1 : 0)
                .accessibilityHidden(!showsBack)
                .allowsHitTesting(showsBack)
        }
        // Paper loses light as it turns away from you.
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.flashcard).fill(.black.opacity(0.14 * lift)).allowsHitTesting(false) }
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.45)
        .overlay {
            Capsule()
                .fill(Theme.paperEdge)
                .frame(width: 3.5)
                .padding(.vertical, Theme.Radius.flashcard * 0.6)
                .opacity(abs(angle - 90) < 7 ? 1 : 0)
        }
        .scaleEffect(1 + 0.05 * lift)
        .offset(y: -14 * lift)
    }
}
