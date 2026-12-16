import SwiftUI

/// The scenery behind the wake-up and bedtime wheels: the page fades into a sunrise with a crayon
/// sun and clouds, or into a starry night with a crescent moon. The title area stays plain.
struct DayBackdrop: View {
    let isNight: Bool

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                LinearGradient(stops: isNight ? nightStops : dawnStops, startPoint: .top, endPoint: .bottom)
                if isNight {
                    Stars()
                        .mask(LinearGradient(stops: [.init(color: .clear, location: 0.22), .init(color: .black, location: 0.42)],
                                             startPoint: .top, endPoint: .bottom))
                    Image(decorative: "deco-moon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size.width * 0.36)
                        .rotationEffect(.degrees(-18))
                        .position(x: size.width * 0.06, y: size.height * 0.6)
                } else {
                    Image(decorative: "deco-sun")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size.width * 0.44)
                        .position(x: size.width * 0.86, y: size.height * 0.45)
                    Image(decorative: "deco-cloud")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size.width * 0.5)
                        .position(x: size.width * 0.06, y: size.height * 0.52)
                    Image(decorative: "deco-cloud")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size.width * 0.62)
                        .scaleEffect(x: -1)
                        .position(x: size.width * 0.92, y: size.height * 0.7)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private var dawnStops: [Gradient.Stop] {
        [.init(color: Theme.background, location: 0.2), .init(color: Theme.dawnPink, location: 0.42),
         .init(color: Theme.dawnTop, location: 0.68), .init(color: Theme.dawnBottom, location: 0.86),
         .init(color: Theme.background, location: 1)]
    }

    private var nightStops: [Gradient.Stop] {
        [.init(color: Theme.background, location: 0.2), .init(color: Theme.nightBottom, location: 0.42),
         .init(color: Theme.nightTop, location: 0.9)]
    }
}

/// A fixed scatter of small stars: the same sky every time, so nothing flickers between renders.
private struct Stars: View {
    var body: some View {
        Canvas { context, size in
            var seed: UInt64 = 7
            for _ in 0..<70 {
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                let x = CGFloat(seed >> 33 % 10_000) / 10_000 * size.width
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                let y = CGFloat(seed >> 33 % 10_000) / 10_000 * size.height
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                let radius = 0.8 + CGFloat(seed >> 60) / 16 * 1.8
                // Keep the wheel's column clear so no star ever sits on a time.
                if x > size.width * 0.24 && x < size.width * 0.76 { continue }
                let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: .color(Color(light: 0xFFE38A, dark: 0xFFE38A).opacity(0.85)))
            }
        }
    }
}
