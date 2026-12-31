import SwiftUI

/// What is woven into the ring: a sleep is a rope laid round it for as long as it lasted; feeds, diapers
/// and pumping are small drawn pieces stuck in at their time. A new one flies up from below and pushes
/// itself in; a new sleep is laid from its start to its end.
struct NestTwigs: View, Animatable {
    /// How far the drawing reaches beyond the nest, in widths of it: room for the way up from the tiles.
    static let reach = CGSize(width: 1.5, height: 3)
    /// One crossing of the rope's two strands every so many degrees.
    private static let twist = 7.0

    let twigs: [Twig]
    /// The outer radius of the nest.
    let ring: CGFloat
    let arriving: UUID?
    var arrival: Double

    nonisolated var animatableData: Double {
        get { arrival }
        set { arrival = newValue }
    }

    var body: some View {
        Canvas { context, size in
            context.translateBy(x: size.width / 2, y: size.height / 2)
            for twig in twigs where twig.kind.isSleep { rope(twig, in: context) }
            for twig in twigs where twig.id != arriving { plant(twig, 1, in: context) }
            // The new one last, over all the others.
            if let twig = twigs.first(where: { $0.id == arriving }) { plant(twig, arrival, in: context) }
        }
        .allowsHitTesting(false)
    }

    /// Stands a piece in the ring, its stem at the bowl and its head outwards. `share` below 1 is on the
    /// way: up along a curve, then down into the weave.
    private func plant(_ twig: Twig, _ share: Double, in context: GraphicsContext) {
        guard share > 0, let name = twig.kind.twigArt else { return }
        let art = context.resolve(Image(name))
        let tilt = twig.from + .degrees((twig.chance - 0.5) * 40)
        let root = NestDial.offset(at: twig.from, radius: ring * (0.63 + 0.05 * twig.chance))
        let outward = NestDial.offset(at: tilt, radius: ring * 0.3)
        // Above its place first, then the last stretch straight in.
        let flight = min(share / 0.78, 1), push = max((share - 0.78) / 0.22, 0)
        let above = CGPoint(x: root.width + outward.width * (1 - push), y: root.height + outward.height * (1 - push))
        let start = CGPoint(x: -ring * 0.35, y: ring * 2.7)
        let bend = CGPoint(x: above.x + (above.x < 0 ? -1 : 1) * ring * 0.5, y: ring * 1.1)
        let rest = 1 - flight
        var context = context
        context.translateBy(x: rest * rest * start.x + 2 * rest * flight * bend.x + flight * flight * above.x,
                            y: rest * rest * start.y + 2 * rest * flight * bend.y + flight * flight * above.y)
        context.rotate(by: tilt - .degrees(rest * 200))
        let height = ring * 0.35 * (1 + rest * 0.7), width = height * art.size.width / art.size.height
        context.draw(art, in: CGRect(x: -width / 2, y: -height, width: width, height: height))
    }

    private func rope(_ twig: Twig, in context: GraphicsContext) {
        let share = twig.id == arriving ? arrival : 1
        guard share > 0 else { return }
        Rope(thickness: ring * 0.05).draw(in: context, from: 0, to: max(twig.sweep.degrees, 3) * share, twist: Self.twist) { degrees, swing in
            let offset = NestDial.offset(at: twig.from + .degrees(degrees), radius: ring * 0.77 + swing)
            return CGPoint(x: offset.width, y: offset.height)
        }
    }
}
