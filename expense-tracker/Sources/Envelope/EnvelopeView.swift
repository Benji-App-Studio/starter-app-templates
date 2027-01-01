import SwiftUI

/// The app's one picture: a watercolour envelope with the money that is left in it. `level` (0...1) is
/// how far the notes stand out of it. `flap` is 1 when it stands open and -1 when it is shut. Both animate.
///
/// `contents` lie in the envelope too, behind its front: cards, a letter.
///
/// The view is square: the lower part is the envelope, the space above it is for the flap and the notes.
struct EnvelopeView<Contents: View>: View, Animatable {
    let tint: Color
    var level: Double
    var flap: Double = 1
    @ViewBuilder var contents: Contents

    /// The part of the square that is the envelope itself.
    private var bodyPart: CGFloat { 0.66 }

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(level, flap) }
        set { level = newValue.first; flap = newValue.second }
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = width * bodyPart
            let top = width - height
            ZStack(alignment: .top) {
                if flap > 0 { openFlap(width: width).offset(y: top - width * 0.3) }
                back(width: width, height: height).offset(y: top)
                notes(width: width, top: top)
                contents.frame(width: width, height: width)
                front(width: width, height: height).offset(y: top)
                if flap < 0 { shutFlap(width: width, height: height).offset(y: top) }
            }
            .frame(width: width, height: width, alignment: .top)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func back(width: CGFloat, height: CGFloat) -> some View {
        UnevenRoundedRectangle(bottomLeadingRadius: width * 0.05, bottomTrailingRadius: width * 0.05)
            .fill(Theme.envelopeInside(tint))
            .overlay { HatchShape(gap: max(width * 0.028, 3)).stroke(tint.opacity(0.35), lineWidth: 0.7) }
            .overlay(alignment: .top) {
                LinearGradient(colors: [.black.opacity(0.14), .clear], startPoint: .top, endPoint: .bottom).frame(height: height * 0.3)
            }
            .clipShape(.rect(bottomLeadingRadius: width * 0.05, bottomTrailingRadius: width * 0.05))
            .frame(width: width, height: height)
    }

    private func openFlap(width: CGFloat) -> some View {
        FlapShape()
            .fill(Theme.envelopeInside(tint))
            .overlay {
                HatchShape(gap: max(width * 0.028, 3)).stroke(tint.opacity(0.35), lineWidth: 0.7)
                    .clipShape(FlapShape().scale(x: 0.86, y: 0.8, anchor: .bottom))
            }
            .overlay { FlapShape().stroke(tint.opacity(0.5), lineWidth: 0.7) }
            .frame(width: width, height: width * 0.3)
            .scaleEffect(y: max(flap, 0.001), anchor: .bottom)
    }

    private func shutFlap(width: CGFloat, height: CGFloat) -> some View {
        FlapShape()
            .rotation(.degrees(180))
            .fill(Theme.envelope(tint))
            .overlay { WashTexture(tint: tint, strength: 0.3).clipShape(FlapShape().rotation(.degrees(180))) }
            .overlay { FlapShape().rotation(.degrees(180)).stroke(tint.opacity(0.55), lineWidth: 0.8) }
            .frame(width: width, height: height * 0.56)
            .shadow(color: Theme.shadow, radius: width * 0.02, y: width * 0.012)
            .scaleEffect(y: max(-flap, 0.001), anchor: .top)
    }

    private func front(width: CGFloat, height: CGFloat) -> some View {
        PocketShape()
            .fill(Theme.envelope(tint))
            .overlay { WashTexture(tint: tint, strength: 0.42).clipShape(PocketShape()) }
            .overlay { CreaseShape().stroke(tint.opacity(0.28), lineWidth: 0.8) }
            .overlay { PocketShape().stroke(tint.opacity(0.55), lineWidth: 0.8) }
            .frame(width: width, height: height)
            .shadow(color: Theme.shadow, radius: width * 0.03, y: -width * 0.006)
    }

    /// Three notes behind each other; the one at the back stands highest. At level 0 they lie below
    /// the cut of the pocket.
    private func notes(width: CGFloat, top: CGFloat) -> some View {
        // Little money still shows a good piece of paper.
        let shown = pow(min(max(level, 0), 1), 0.6)
        return ZStack(alignment: .top) {
            ForEach(0..<3, id: \.self) { index in
                let rise = width * (0.27 - 0.075 * CGFloat(index)) * shown - width * 0.23 * (1 - shown)
                Banknote()
                    .frame(width: width * 0.8)
                    .rotationEffect(.degrees([-3.5, 2.5, -0.8][index] * shown))
                    .offset(x: width * [-0.015, 0.02, 0][index], y: top - rise + width * 0.02)
            }
        }
        .frame(width: width, height: width, alignment: .top)
    }
}

extension EnvelopeView where Contents == EmptyView {
    init(tint: Color, level: Double, flap: Double = 1) {
        self.init(tint: tint, level: level, flap: flap) { EmptyView() }
    }
}

/// One note that goes out of an envelope and away over the top of the screen. It moves on its own, not
/// with the notes that stay: their spring would carry it along.
struct LeavingNote: View, Animatable {
    /// 0: in the envelope. 1: gone.
    var way: Double
    let level: Double
    var animatableData: Double {
        get { way }
        set { way = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            if way > 0, way < 1 {
                Banknote()
                    .frame(width: width * 0.8)
                    .rotationEffect(.degrees(-16 * way))
                    .offset(x: width * (0.1 + 0.3 * way * way),
                            y: width * (0.36 - 0.2 * pow(min(max(level, 0), 1), 0.6)) - way * way * max(width * 4, 900))
            }
        }
    }
}

/// The watercolour itself: the pigment picture of the asset catalog, in any colour.
struct WashTexture: View {
    let tint: Color
    var strength = 0.4

    var body: some View {
        Color.clear
            .overlay {
                Image(decorative: "WashTile")
                    .resizable()
                    .scaledToFill()
                    .scaleEffect(1.25)
                    .foregroundStyle(tint.opacity(strength))
            }
            .clipped()
    }
}
