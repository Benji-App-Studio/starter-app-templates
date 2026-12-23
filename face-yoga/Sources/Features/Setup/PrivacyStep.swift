import SwiftUI

/// Mira in the middle with small portraits on two rings around her, and one line about privacy.
struct PrivacyStep: View {
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Ring radii and portrait size as fractions of the square. The outer ring plus half a
    /// portrait stays inside the square, and the rings are further apart than a portrait is wide.
    private static let outer = 0.42
    private static let inner = 0.25
    private static let portrait = 0.13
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
                        Circle().strokeBorder(Theme.hairline, lineWidth: 1).frame(width: side * Self.outer * 2, height: side * Self.outer * 2)
                        Circle().strokeBorder(Theme.hairline, lineWidth: 1).frame(width: side * Self.inner * 2, height: side * Self.inner * 2)
                        ArtCircle(name: Art.Exercise.templeCircles, size: side * 0.32, tint: .peach)
                        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
                            let turn = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 360) * Self.degreesPerSecond
                            ZStack {
                                ForEach(orbit.indices, id: \.self) { index in
                                    let item = orbit[index]
                                    let radians = (item.angle + turn * (item.ring < 1 ? -1 : 1)) * .pi / 180
                                    let radius = side * (item.ring < 1 ? Self.inner : Self.outer)
                                    Image(decorative: item.art)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: side * Self.portrait, height: side * Self.portrait)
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
