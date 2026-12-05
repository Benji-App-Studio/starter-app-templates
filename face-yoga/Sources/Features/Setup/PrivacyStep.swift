import SwiftUI

/// Mira in the middle with small portraits on two rings around her, and one line about privacy.
struct PrivacyStep: View {
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How fast the rings turn.
    private static let degreesPerSecond = 3.0

    private let orbit: [(art: String, ring: Double, angle: Double)] = [
        (Art.after(1), 1, -70), (Art.after(2), 0.72, -20), (Art.after(3), 1, 30),
        (Art.before(1), 0.72, 120), (Art.before(3), 1, 160), (Art.before(2), 1, 230),
    ]

    var body: some View {
        StepScaffold(title: "Your face, your phone, nobody else") {
            VStack(spacing: Theme.Spacing.lg) {
                GeometryReader { proxy in
                    let side = min(proxy.size.width, proxy.size.height)
                    let centre = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
                    ZStack {
                        Circle().strokeBorder(Theme.hairline, lineWidth: 1).frame(width: side * 0.95, height: side * 0.95)
                        Circle().strokeBorder(Theme.hairline, lineWidth: 1).frame(width: side * 0.68, height: side * 0.68)
                        ArtCircle(name: Art.Exercise.templeCircles, size: side * 0.36, tint: .peach)
                        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
                            let turn = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 360) * Self.degreesPerSecond
                            ZStack {
                                ForEach(orbit.indices, id: \.self) { index in
                                    let item = orbit[index]
                                    let radians = (item.angle + turn * (item.ring < 1 ? -1 : 1)) * .pi / 180
                                    let radius = side * 0.475 * item.ring
                                    Image(item.art)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: side * 0.16, height: side * 0.16)
                                        .clipShape(.circle)
                                        .overlay { Circle().strokeBorder(Theme.surface, lineWidth: 2) }
                                        .offset(x: cos(radians) * radius, y: sin(radians) * radius)
                                }
                            }
                            .frame(width: side, height: side)
                        }
                    }
                    .position(centre)
                }
                .aspectRatio(1, contentMode: .fit)
                .accessibilityHidden(true)
                Label(ShowcaseConfig.privacyLine, systemImage: "lock.fill")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }
}
