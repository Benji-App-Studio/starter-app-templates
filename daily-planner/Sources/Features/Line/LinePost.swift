import SwiftUI

/// The two ends of the day, where the rope is tied: the sun where you get up and the moon where you
/// go to bed. `side` is where the rope leaves (morning) or arrives (night).
struct LinePost: View {
    let isMorning: Bool
    let minute: Int
    let side: RopeSide
    /// Before the morning and after bedtime Lumi sleeps on the moon.
    var asleep = false
    var travel: CGFloat = 0
    let onChange: () -> Void

    var body: some View {
        Button(action: onChange) {
            HStack(spacing: Theme.Spacing.sm) {
                if side == .leading { Spacer(minLength: 90) }
                picture
                VStack(alignment: .leading, spacing: 1) {
                    Text(isMorning ? "Up" : "Bed").font(Theme.Typeface.subheadline)
                    Text(TimeText.clock(minute))
                        .font(Theme.Typeface.title3.monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .foregroundStyle(Sky.ink(at: minute))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                if side == .trailing { Spacer(minLength: 90) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .frame(minHeight: 84)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Changes the time")
        .overlay { PostRope(isMorning: isMorning, side: side, travel: travel).allowsHitTesting(false) }
    }

    @ViewBuilder
    private var picture: some View {
        if asleep {
            SleepingLumi().frame(width: 76, height: 76)
        } else {
            Image(decorative: isMorning ? "deco-sun" : "deco-moon")
                .resizable()
                .scaledToFit()
                .frame(width: 58, height: 58)
        }
    }
}

/// Lumi on the moon, which swings a little.
struct SleepingLumi: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(decorative: "lumi-sleep")
            .resizable()
            .scaledToFit()
            .phaseAnimator(reduceMotion ? [0.0] : [-1.0, 1.0]) { view, swing in
                view.rotationEffect(.degrees(swing * 4), anchor: .top)
            } animation: { _ in .easeInOut(duration: 2.2) }
            .accessibilityHidden(true)
    }
}

/// The end of the rope: a knot, a short stretch and the wheel where it turns.
private struct PostRope: View, Animatable {
    let isMorning: Bool
    let side: RopeSide
    var travel: CGFloat

    var animatableData: CGFloat {
        get { travel }
        set { travel = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let radius = Theme.Size.pulley
            let edge = Theme.Spacing.gutter + radius
            let wheel = CGPoint(x: side == .leading ? edge : size.width - edge, y: size.height / 2)
            let outer = wheel.x + (side == .leading ? 2 - radius : radius - 2)
            let knot = side == .leading ? edge + 78 : size.width - edge - 78
            let curve = RopeCurve(from: min(wheel.x, knot), to: max(wheel.x, knot), y: wheel.y, sag: 4)
            context.rope(curve.path(reversed: side == .leading), travel: travel)
            var drop = Path()
            drop.move(to: CGPoint(x: outer, y: isMorning ? wheel.y : -1))
            drop.addLine(to: CGPoint(x: outer, y: isMorning ? size.height + 1 : wheel.y))
            context.rope(drop, travel: travel)
            context.pulley(at: wheel, turn: Angle(radians: travel / radius))
            context.fill(Path(ellipseIn: CGRect(x: knot - 5, y: wheel.y - 5, width: 10, height: 10)), with: .color(Theme.ropeEdge))
            context.fill(Path(ellipseIn: CGRect(x: knot - 3.6, y: wheel.y - 3.6, width: 7.2, height: 7.2)), with: .color(Theme.rope))
        }
        .accessibilityHidden(true)
    }
}
