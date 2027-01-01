import SwiftUI

/// The glass cover that stands over the plate during a fast, seen from above.
struct GlassDome: View {
    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle().fill(RadialGradient(colors: [.white.opacity(0.06), Theme.water.opacity(0.26)], center: .center, startRadius: size * 0.16, endRadius: size * 0.5))
                Circle().strokeBorder(Theme.line, lineWidth: 3)
                Circle().inset(by: 7).strokeBorder(.white.opacity(0.65), lineWidth: 2)
                Circle().inset(by: size * 0.09).trim(from: 0.53, to: 0.68).stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: size * 0.032, lineCap: .round))
                Circle().inset(by: size * 0.09).trim(from: 0.71, to: 0.73).stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: size * 0.032, lineCap: .round))
                Circle().inset(by: size * 0.11).trim(from: 0.06, to: 0.15).stroke(.white.opacity(0.5), style: StrokeStyle(lineWidth: size * 0.018, lineCap: .round))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
