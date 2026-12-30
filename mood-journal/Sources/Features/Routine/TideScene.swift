import SwiftUI

/// The breathing guide: a sea that rises as you breathe in and falls as you breathe out, with Pip on
/// a lily leaf on top of it. Over a session the sky goes from dusk to dawn, so the light is the
/// progress. Every value here is animated from outside; the water adds its own slow movement.
struct TideScene: View, Animatable {
    /// 0 is the end of a breath out, 1 is the top of a breath in.
    var fullness: Double
    /// 0 at the start of a session, 1 at its end.
    var dawn: Double
    /// 1 holds the water between the words and the controls, for the pages before and after.
    var resting: Double
    let isStill: Bool

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(fullness, AnimatablePair(dawn, resting)) }
        set {
            fullness = newValue.first
            dawn = newValue.second.first
            resting = newValue.second.second
        }
    }

    private static let far = Swell(amplitude: 9, length: 330, speed: 0.5, phase: 0.3)
    private static let middle = Swell(amplitude: 12, length: 430, speed: -0.42, phase: 1.9)
    /// The one that carries Pip.
    private static let carrier = Swell(amplitude: 11, length: 520, speed: 0.6, phase: 3.2)
    private static let near = Swell(amplitude: 13, length: 460, speed: -0.55, phase: 5.1)
    private static let motes = (0..<26).map { TideMote($0) }

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(paused: isStill)) { timeline in
                let time = isStill ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600)
                scene(TideFrame(size: proxy.size, fullness: fullness, resting: resting), time: time)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func scene(_ frame: TideFrame, time: Double) -> some View {
        let lift = Self.carrier.height(at: frame.size.width / 2, time: time, strength: 1)
        let slope = Self.carrier.height(at: frame.size.width / 2 + 40, time: time, strength: 1)
            - Self.carrier.height(at: frame.size.width / 2 - 40, time: time, strength: 1)
        let tilt = Angle.radians(-atan(Double(slope) / 80) * 0.55)
        return ZStack(alignment: .top) {
            sky(time: time)
            Canvas { context, _ in
                drawSun(in: context, frame: frame)
                drawMotes(in: context, frame: frame, time: time)
                drawWater(Self.far, rise: 26, depth: 0.5, in: context, frame: frame, time: time)
                drawSunPath(in: context, frame: frame, time: time)
                drawWater(Self.middle, rise: 11, depth: 0.55, in: context, frame: frame, time: time)
                drawShafts(in: context, frame: frame, time: time)
                drawRipples(inFront: false, in: context, frame: frame, time: time, lift: lift)
            }
            pip(frame)
                .scaleEffect(y: -1, anchor: .bottom)
                .opacity(0.22)
                .blur(radius: 3)
                .rotationEffect(-tilt, anchor: .bottom)
                .offset(y: frame.level - lift - frame.pip * TideFrame.waterline - frame.pip * 0.16)
            pip(frame)
                .rotationEffect(tilt, anchor: UnitPoint(x: 0.5, y: TideFrame.waterline))
                .offset(y: frame.level - lift - frame.pip * TideFrame.waterline)
            Canvas { context, _ in
                drawRipples(inFront: true, in: context, frame: frame, time: time, lift: lift)
                drawWater(Self.near, rise: -frame.pip * 0.13, depth: 0.62, in: context, frame: frame, time: time)
            }
        }
    }

    private func pip(_ frame: TideFrame) -> some View {
        Image("pip-float")
            .resizable()
            .scaledToFit()
            .frame(width: frame.pip, height: frame.pip)
            .frame(maxWidth: .infinity)
    }

    // MARK: Sky

    private func sky(time: Double) -> some View {
        let top = mix(Theme.Tide.skyTop), middle = mix(Theme.Tide.skyMiddle), low = mix(Theme.Tide.skyLow)
        let drift = Float(sin(time * 0.21)) * 0.09, sway = Float(cos(time * 0.17)) * 0.07
        return MeshGradient(width: 3, height: 3, points: [
            [0, 0], [0.5, 0], [1, 0],
            [0, 0.42 + sway], [0.5 + drift, 0.46 - sway], [1, 0.4 - drift],
            [0, 1], [0.5, 1], [1, 1],
        ], colors: [
            top, middle, top,
            middle, low, middle,
            low, middle, low,
        ])
    }

    private func mix(_ pair: (dusk: Color, dawn: Color)) -> Color { pair.dusk.mix(with: pair.dawn, by: dawn) }

    /// It waits under the horizon and comes up behind Pip as the session goes on.
    private func drawSun(in context: GraphicsContext, frame: TideFrame) {
        let radius = frame.size.width * (0.17 + 0.05 * fullness)
        let center = CGPoint(x: frame.size.width / 2, y: frame.sunset + (frame.sunrise - frame.sunset) * dawn)
        let glow = radius * (2.6 + 0.5 * fullness)
        context.fill(Path(ellipseIn: CGRect(x: center.x - glow, y: center.y - glow, width: glow * 2, height: glow * 2)),
                     with: .radialGradient(Gradient(colors: [Theme.Tide.sun.opacity(0.55 + 0.2 * fullness), Theme.Tide.sun.opacity(0)]),
                                           center: center, startRadius: radius * 0.4, endRadius: glow))
        context.fill(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                     with: .radialGradient(Gradient(colors: [Theme.Tide.light.opacity(0.95), Theme.Tide.sun.opacity(0.85)]),
                                           center: center, startRadius: 0, endRadius: radius))
    }

    /// Specks of light that the breath lifts out of the water.
    private func drawMotes(in context: GraphicsContext, frame: TideFrame, time: Double) {
        for mote in Self.motes {
            let climb = mote.climb(at: time)
            let x = frame.size.width * mote.x + CGFloat(sin(time * mote.sway + mote.seed)) * 16
            let y = frame.level - CGFloat(climb) * frame.level * 0.85
            // The lights go out before they reach the words.
            let clear = min(max(Double(y - Theme.Size.tideWords) / 60, 0), 1)
            let strength = sin(climb * .pi) * (0.25 + 0.6 * fullness) * clear
            let radius = mote.radius * (0.8 + 0.5 * fullness)
            context.fill(Path(ellipseIn: CGRect(x: x - radius * 2, y: y - radius * 2, width: radius * 4, height: radius * 4)),
                         with: .radialGradient(Gradient(colors: [Theme.Tide.light.opacity(strength), Theme.Tide.light.opacity(0)]),
                                               center: CGPoint(x: x, y: y), startRadius: 0, endRadius: radius * 2))
        }
    }

    // MARK: Water

    /// One sheet of water. `rise` moves its level above the one that carries Pip.
    private func drawWater(_ swell: Swell, rise: CGFloat, depth: Double, in context: GraphicsContext, frame: TideFrame, time: Double) {
        let level = frame.level - rise
        let body = swell.body(width: frame.size.width, level: level, bottom: frame.size.height, time: time, strength: 1)
        context.fill(body, with: .linearGradient(
            Gradient(colors: [mix(Theme.Tide.waterTop).opacity(depth), mix(Theme.Tide.waterDeep).opacity(min(depth + 0.3, 1))]),
            startPoint: CGPoint(x: 0, y: level - swell.amplitude), endPoint: CGPoint(x: 0, y: frame.size.height)))
        context.stroke(swell.line(width: frame.size.width, level: level, time: time, strength: 1),
                       with: .linearGradient(Gradient(colors: [Theme.Tide.light.opacity(0.1), Theme.Tide.light.opacity(0.75), Theme.Tide.light.opacity(0.1)]),
                                             startPoint: .zero, endPoint: CGPoint(x: frame.size.width, y: 0)), lineWidth: 1.5)
    }

    /// The sun's light on the water: short bars that slide against each other.
    private func drawSunPath(in context: GraphicsContext, frame: TideFrame, time: Double) {
        for step in 0..<11 {
            let far = Double(step) / 10
            let y = frame.level + 6 + CGFloat(far * far) * (frame.size.height - frame.level) * 0.8
            let width = frame.size.width * (0.13 + 0.3 * far) * (0.8 + 0.2 * sin(time * 1.1 + far * 9))
            let x = frame.size.width / 2 + CGFloat(sin(time * 0.8 + far * 7)) * 12 - width / 2
            context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: width, height: 3 + 5 * far)),
                         with: .color(Theme.Tide.sun.opacity((0.18 + 0.4 * dawn) * (1 - far * 0.75))))
        }
    }

    /// Light that falls through the water, slowly swinging. It is what you see at the top of a breath.
    private func drawShafts(in context: GraphicsContext, frame: TideFrame, time: Double) {
        var soft = context
        soft.addFilter(.blur(radius: 14))
        let top = frame.level + 10, bottom = frame.size.height
        for shaft in 0..<5 {
            let place = Double(shaft) / 4
            let swing = CGFloat(sin(time * 0.23 + place * 5)) * 26
            let x = frame.size.width * CGFloat(0.12 + 0.76 * place)
            let spread = (x - frame.size.width / 2) * 0.55 + swing
            let width = 16 + 12 * CGFloat(sin(place * 9) + 1)
            var beam = Path()
            beam.move(to: CGPoint(x: x - width / 2, y: top))
            beam.addLine(to: CGPoint(x: x + width / 2, y: top))
            beam.addLine(to: CGPoint(x: x + spread + width * 1.6, y: bottom))
            beam.addLine(to: CGPoint(x: x + spread - width * 1.6, y: bottom))
            beam.closeSubpath()
            let strength = (0.2 + 0.16 * sin(time * 0.4 + place * 7)) * (0.5 + 0.5 * fullness)
            soft.fill(beam, with: .linearGradient(Gradient(colors: [Theme.Tide.light.opacity(strength), Theme.Tide.light.opacity(0)]),
                                                  startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: bottom)))
        }
    }

    /// Rings on the water around the leaf, wider and fainter as they go: the far half behind Pip, the
    /// near half in front.
    private func drawRipples(inFront: Bool, in context: GraphicsContext, frame: TideFrame, time: Double, lift: CGFloat) {
        for number in 0..<3 {
            let age = (time / 5.4 + Double(number) / 3).truncatingRemainder(dividingBy: 1)
            let width = frame.pip * (0.8 + 1.1 * age)
            let height = width * 0.17
            let ring = Path { path in
                path.addArc(center: .zero, radius: width / 2, startAngle: .zero, endAngle: .degrees(180), clockwise: !inFront)
            }
            let flat = CGAffineTransform(translationX: frame.size.width / 2, y: frame.level - lift + 4).scaledBy(x: 1, y: height / width)
            context.stroke(ring.applying(flat), with: .color(Theme.Tide.light.opacity((1 - age) * min(age * 6, 1) * 0.6)), lineWidth: 1.8 - age)
        }
    }
}
