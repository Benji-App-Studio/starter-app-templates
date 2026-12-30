import SwiftUI

/// Draws one frame of `SkyScene`.
struct SkyPainter {
    let haze: Double
    let sun: Double
    let hills: Double
    let walk: Double
    let storm: Double
    let isNight: Bool
    /// 1 is clouds without a line and half as strong, for skies that text stands on.
    var softness = 0.0

    /// How high the sun stands, 0 at the horizon and 1 at noon.
    private var height: Double { max(0, sin(sun * .pi)) }

    func paint(in context: inout GraphicsContext, size full: CGSize, headroom: Double, time: Double) {
        let size = CGSize(width: full.width, height: full.height - headroom)
        guard size.width > 0, size.height > 0 else { return }
        paintAir(in: &context, size: full)
        context.translateBy(x: 0, y: headroom)
        if isNight { paintStars(in: &context, size: size, time: time) }
        paintSun(in: &context, size: size, time: time)
        paintClouds(in: &context, size: size, time: time)
        if storm > 0.35 { paintRain(in: &context, size: size, time: time) }
        if hills > 0 { paintHills(in: &context, size: size) }
    }

    // MARK: Air

    private func paintAir(in context: inout GraphicsContext, size: CGSize) {
        let top = Theme.Sky.top.mix(with: Theme.Sky.storm, by: storm * 0.75)
        let low = Theme.Sky.bottom
            .mix(with: Theme.Sky.dawn, by: (1 - height) * 0.75 * min(1, hills * 2) * (1 - storm))
            .mix(with: Theme.Sky.storm, by: storm * 0.4)
        let floor = size.height * (1 - 0.22 * hills)
        context.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .linearGradient(Gradient(colors: [top, low]), startPoint: .zero, endPoint: CGPoint(x: 0, y: floor)))
    }

    private func paintStars(in context: inout GraphicsContext, size: CGSize, time: Double) {
        for index in 0..<26 {
            // A fixed scatter: the same star is always in the same place.
            let x = scatter(index, 12.99)
            let y = scatter(index, 78.23) * 0.55
            let twinkle = 0.55 + 0.45 * sin(time * (0.5 + x) + Double(index))
            let radius = 0.7 + 1.1 * y
            context.fill(Path(ellipseIn: CGRect(x: x * size.width - radius, y: y * size.height - radius, width: radius * 2, height: radius * 2)),
                         with: .color(Theme.Sky.star.opacity(twinkle * (1 - haze * 0.8) * (1 - storm))))
        }
    }

    /// A number from 0 to 1 that looks random but is the same every time.
    private func scatter(_ index: Int, _ seed: Double) -> Double {
        let value = sin(Double(index + 1) * seed) * 43_758.545
        return value - value.rounded(.down)
    }

    // MARK: Sun

    private func paintSun(in context: inout GraphicsContext, size: CGSize, time: Double) {
        let radius = min(size.width, size.height) * 0.085
        // The horizon goes down with the hills.
        let ground = size.height * (0.80 + 0.22 * (1 - hills))
        let centre = CGPoint(x: size.width * (0.10 + 0.80 * sun), y: ground - (ground - radius * 2.6) * height + radius * 0.8)
        let light = 1 - storm * 0.9
        var glow = context
        glow.opacity = light
        glow.fill(Path(ellipseIn: CGRect(x: centre.x - radius * 5, y: centre.y - radius * 5, width: radius * 10, height: radius * 10)),
                  with: .radialGradient(Gradient(colors: [Theme.Sky.sun.opacity(isNight ? 0.22 : 0.42), Theme.Sky.sun.opacity(0)]),
                                        center: centre, startRadius: radius * 0.6, endRadius: radius * 5))
        if !isNight {
            for ray in 0..<12 {
                let angle = Double(ray) / 12 * 2 * .pi + time * 0.06
                var beam = Path()
                beam.move(to: CGPoint(x: centre.x + cos(angle) * radius * 1.32, y: centre.y + sin(angle) * radius * 1.32))
                beam.addLine(to: CGPoint(x: centre.x + cos(angle) * radius * 1.68, y: centre.y + sin(angle) * radius * 1.68))
                glow.stroke(beam, with: .color(Theme.Sky.sun), style: StrokeStyle(lineWidth: radius * 0.16, lineCap: .round))
            }
        }
        let disc = Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2))
        glow.fill(disc, with: .color(Theme.Sky.sun))
        glow.stroke(disc, with: .color(Theme.Sky.sunLine), lineWidth: 1.2)
        if isNight {
            for crater in [(x: -0.32, y: -0.18, radius: 0.20), (x: 0.26, y: 0.24, radius: 0.26), (x: 0.18, y: -0.42, radius: 0.12)] {
                let size = radius * crater.radius
                glow.fill(Path(ellipseIn: CGRect(x: centre.x + radius * crater.x - size, y: centre.y + radius * crater.y - size, width: size * 2, height: size * 2)),
                          with: .color(Theme.Sky.sunLine.opacity(0.6)))
            }
        }
    }

    // MARK: Clouds and rain

    private func paintClouds(in context: inout GraphicsContext, size: CGSize, time: Double) {
        // Clouds keep their proportions on short, wide scenes.
        let reach = min(size.width, size.height * 1.5)
        for (index, cloud) in SkyCloud.all.enumerated() {
            let presence = smooth((haze - cloud.threshold) / 0.14 + 0.5)
            guard presence > 0.001 else { continue }
            let width = cloud.width * reach
            let span = size.width + width * 2
            let drift = time * (3 + cloud.depth * 7) - walk * size.width * (0.15 + cloud.depth * 0.55)
            var x = (cloud.x * size.width + drift).truncatingRemainder(dividingBy: span)
            if x < 0 { x += span }
            x -= width
            // Leaves on the side it stands on.
            x += (1 - presence) * (index.isMultiple(of: 2) ? 1 : -1) * (size.width + width)
            let bob = sin(time * 0.35 + Double(index)) * 2
            let box = CGRect(x: x - width / 2, y: cloud.y * size.height * (hills > 0 ? 1 : 1.25) + bob, width: width, height: width * CloudShape.ratio)
            let shape = CloudShape(variant: cloud.variant).path(in: box)
            let body = Theme.Sky.cloud.mix(with: Theme.Sky.storm, by: storm * 0.55)
            let shade = Theme.Sky.cloudShade.mix(with: Theme.Sky.storm, by: storm * 0.8)
            context.opacity = 1 - 0.4 * softness
            context.fill(shape, with: .linearGradient(Gradient(colors: [body, body, shade]),
                                                      startPoint: CGPoint(x: 0, y: box.minY), endPoint: CGPoint(x: 0, y: box.maxY)))
            context.stroke(shape, with: .color(Theme.Sky.cloudLine.mix(with: Theme.Sky.storm, by: storm * 0.6).opacity((0.35 + cloud.depth * 0.45) * (1 - softness))), lineWidth: 1.1)
            context.opacity = 1
        }
    }

    private func paintRain(in context: inout GraphicsContext, size: CGSize, time: Double) {
        let strength = (storm - 0.35) / 0.65
        var drops = Path()
        for index in 0..<Int(20 + 40 * strength) {
            let column = (Double(index) * 0.618_034).truncatingRemainder(dividingBy: 1)
            let start = (Double(index) * 0.381_966).truncatingRemainder(dividingBy: 1)
            let fall = (start + time * (0.9 + column * 0.5)).truncatingRemainder(dividingBy: 1)
            let point = CGPoint(x: column * size.width * 1.1 - fall * 18, y: size.height * (0.25 + 0.75 * fall))
            drops.move(to: point)
            drops.addLine(to: CGPoint(x: point.x - 2.4, y: point.y + 11))
        }
        context.stroke(drops, with: .color(Theme.Sky.rain.opacity(0.65 * strength)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
    }

    // MARK: Hills

    /// Each line of hills: how high it stands, how it swings, and how much it moves with the camera.
    private static let ranges: [(level: Double, swing: Double, length: Double, phase: Double, depth: Double)] = [
        (0.755, 0.030, 1.35, 0.4, 0.25), (0.815, 0.036, 1.10, 2.6, 0.50), (0.895, 0.030, 1.60, 4.4, 1.00),
    ]

    private func ground(_ index: Int, at x: Double, size: CGSize) -> Double {
        let range = Self.ranges[index]
        let angle = (x / size.width + walk * range.depth) / range.length * 2 * .pi + range.phase
        let sink = (1 - hills) * size.height * (0.30 + 0.06 * Double(index))
        return size.height * (range.level + range.swing * sin(angle) + range.swing * 0.35 * sin(angle * 2.3)) + sink
    }

    private func paintHills(in context: inout GraphicsContext, size: CGSize) {
        let colors = [Theme.Sky.hillBack, Theme.Sky.hillMiddle, Theme.Sky.hillFront]
        for index in Self.ranges.indices {
            if index > 0 { paintTrees(on: index - 1, in: &context, size: size) }
            var line = Path()
            line.move(to: CGPoint(x: 0, y: ground(index, at: 0, size: size)))
            for x in stride(from: 6, through: size.width + 6, by: 6) {
                line.addLine(to: CGPoint(x: x, y: ground(index, at: x, size: size)))
            }
            var body = line
            body.addLine(to: CGPoint(x: size.width + 6, y: size.height))
            body.addLine(to: CGPoint(x: 0, y: size.height))
            body.closeSubpath()
            let color = colors[index].mix(with: Theme.Sky.storm, by: storm * 0.45)
            let top = size.height * Self.ranges[index].level
            context.fill(body, with: .linearGradient(Gradient(colors: [color.mix(with: .white, by: isNight ? 0.04 : 0.22), color]),
                                                     startPoint: CGPoint(x: 0, y: top - 20), endPoint: CGPoint(x: 0, y: top + size.height * 0.16)))
            context.stroke(line, with: .color(Theme.Sky.hillLine.mix(with: Theme.Sky.storm, by: storm * 0.5).opacity(0.7)), lineWidth: 1.2)
        }
    }

    /// Round trees on thin stems, as in the app's illustrations.
    private func paintTrees(on index: Int, in context: inout GraphicsContext, size: CGSize) {
        let range = Self.ranges[index]
        let unit = min(size.width, size.height) * (0.020 + 0.008 * Double(index))
        for tree in 0..<4 {
            var place = (Double(tree) * 0.43 + Double(index) * 0.21 + 0.05 - walk * range.depth).truncatingRemainder(dividingBy: 1.5)
            if place < 0 { place += 1.5 }
            let x = (place - 0.2) * size.width
            let foot = ground(index, at: x, size: size) + 3
            var stem = Path()
            stem.move(to: CGPoint(x: x, y: foot))
            stem.addLine(to: CGPoint(x: x, y: foot - unit * 3))
            context.stroke(stem, with: .color(Theme.Sky.hillLine), lineWidth: 1.6)
            let crown = Path(ellipseIn: CGRect(x: x - unit, y: foot - unit * 4.4, width: unit * 2, height: unit * 2))
            context.fill(crown, with: .color((tree.isMultiple(of: 2) ? Theme.Sky.treeWarm : Theme.Sky.treeCool).mix(with: Theme.Sky.storm, by: storm * 0.5)))
            context.stroke(crown, with: .color(Theme.Sky.hillLine), lineWidth: 1)
        }
    }

    private func smooth(_ value: Double) -> Double {
        let t = min(1, max(0, value))
        return t * t * (3 - 2 * t)
    }
}
