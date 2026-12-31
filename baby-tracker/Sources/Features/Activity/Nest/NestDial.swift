import SwiftUI

/// The last 24 hours as a nest seen from above. Noon is at the top, midnight at the bottom. Everything
/// logged is a twig in its family's colour at the time it happened; the sun or the moon stands at now.
struct NestDial: View {
    var entries: [LogEntry] = []
    /// Nil in onboarding, where there is no day yet and so no sun.
    var now: Date?
    var isNight = false
    /// 0...1: how far round the nest is woven.
    var woven = 1.0
    /// Shows where the rest of the ring will go.
    var showsGhost = false
    /// An entry on its way into the nest, and how far it has come.
    var arriving: UUID?
    var arrival = 1.0

    /// Of the outer radius, the way the nest is drawn.
    static let bowl = 0.589
    private static let day: TimeInterval = 86_400

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                Image("art-nest")
                    .resizable()
                    .interpolation(.high)
                    .opacity(showsGhost ? 0.16 : 0)
                Image("art-nest")
                    .resizable()
                    .interpolation(.high)
                    .mask { Weave(progress: woven) }
                if let now {
                    // Clear of the newest twig, which always points at it.
                    Image(isNight ? "art-moon" : "art-sun")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: side * 0.13)
                        .offset(Self.offset(at: Self.angle(of: now), radius: side / 2 * 1.09))
                }
            }
            .frame(width: side, height: side)
            // Drawn far beyond the nest without taking part in its layout.
            .overlay {
                if let now {
                    NestTwigs(twigs: twigs(until: now), ring: side / 2, arriving: arriving, arrival: arrival)
                        // A new piece is out of sight at once; only its way in is animated.
                        .animation(nil, value: arriving)
                        .frame(width: side * NestTwigs.reach.width, height: side * NestTwigs.reach.height)
                }
            }
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func twigs(until now: Date) -> [Twig] {
        let since = now.addingTimeInterval(-Self.day)
        return entries.filter { !$0.kind.isAllDay && $0.finish(at: now) > since && $0.start <= now }.map { entry in
            let start = max(entry.start, since)
            return Twig(id: entry.id, kind: entry.kind, from: Self.angle(of: start),
                        sweep: entry.kind.isSleep ? .degrees(entry.finish(at: now).timeIntervalSince(start) / Self.day * 360) : .zero)
        }
    }

    /// Clockwise from the top, where noon is.
    static func angle(of date: Date) -> Angle {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        let minutes = Double((parts.hour ?? 0) * 60 + (parts.minute ?? 0))
        return .degrees((minutes - 720) / 1440 * 360)
    }

    static func offset(at angle: Angle, radius: CGFloat) -> CGSize {
        CGSize(width: sin(angle.radians) * radius, height: -cos(angle.radians) * radius)
    }
}
