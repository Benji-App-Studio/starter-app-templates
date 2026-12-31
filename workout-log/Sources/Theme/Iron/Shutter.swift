import SwiftUI

/// A steel roller shutter with the app's name painted across it. `progress` runs from 0 (open) over 1
/// (down) to 2 (open again). Under Reduce Motion the screen fades to steel and back.
struct Shutter: View, Animatable {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    private static let slat: CGFloat = 46
    private static let rail: CGFloat = 30

    var body: some View {
        let cover = progress > 1 ? 2 - progress : progress
        Group {
            if reduceMotion {
                Theme.heroTop.opacity(cover)
            } else {
                Canvas { context, size in
                    draw(in: &context, size: size, bottom: (size.height + Self.rail) * cover)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    /// Everything hangs on the bottom edge, so the slats roll down from above the screen.
    private func draw(in context: inout GraphicsContext, size: CGSize, bottom: CGFloat) {
        guard bottom > 0 else { return }
        let steel = GraphicsContext.Shading.linearGradient(
            Gradient(colors: [Theme.shutterLight, Theme.shutterDark]),
            startPoint: .zero, endPoint: CGPoint(x: 0, y: Self.slat), options: .repeat
        )
        var slats = context
        slats.translateBy(x: 0, y: bottom - Self.rail)
        slats.fill(Path(CGRect(x: 0, y: -size.height, width: size.width, height: size.height)), with: steel)
        for index in 1...Int(size.height / Self.slat) + 1 {
            let y = -CGFloat(index) * Self.slat
            slats.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 2)), with: .color(Theme.heroBottom))
        }
        let name = context.resolve(Text(AppConfig.name.uppercased()).font(Theme.Typeface.splash).foregroundStyle(Theme.accent))
        slats.draw(name, at: CGPoint(x: size.width / 2, y: -size.height * 0.52))

        let rail = CGRect(x: 0, y: bottom - Self.rail, width: size.width, height: Self.rail)
        context.fill(Path(rail), with: .color(Theme.heroBottom))
        context.fill(Path(CGRect(x: 0, y: rail.minY, width: size.width, height: 4)), with: .color(Theme.accent))
        let grip = CGRect(x: size.width / 2 - 34, y: rail.midY - 1, width: 68, height: 8)
        context.fill(Path(roundedRect: grip, cornerRadius: 4), with: .color(Theme.onHeroMuted))
    }
}
