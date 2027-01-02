import SwiftUI

/// The sky of the chosen theme, two hills, and the sill in front of them.
struct SkyView: View {
    let theme: HomeTheme
    let layout: SillLayout
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [theme.top, theme.bottom], startPoint: .top, endPoint: .bottom)
            if scheme == .dark { stars } else { sun }
            Hill(height: 0.19, phase: 0.6).fill(theme.hills.0).opacity(0.75).frame(height: layout.sill)
            Hill(height: 0.11, phase: 2.6).fill(theme.hills.1).opacity(0.75).frame(height: layout.sill)
            sill
        }
        .frame(width: layout.size.width, height: layout.size.height)
        .accessibilityHidden(true)
    }

    /// Soft light behind the flower.
    private var sun: some View {
        RadialGradient(colors: [.white.opacity(0.75), .white.opacity(0)], center: UnitPoint(x: 0.5, y: layout.center.y / layout.size.height), startRadius: 0, endRadius: layout.radius * 1.5)
    }

    private var stars: some View {
        Canvas { context, size in
            for index in 0..<46 {
                let x = FlowerDrawing.noise(index) * size.width, y = FlowerDrawing.noise(index + 90) * layout.sill * 0.8, dot = 0.8 + FlowerDrawing.noise(index + 41) * 1.5
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: dot, height: dot)), with: .color(.white.opacity(0.18 + 0.5 * FlowerDrawing.noise(index + 7))))
            }
        }
    }

    private var sill: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Color(light: 0xFFFFFF, dark: 0x4A3550), Color(light: 0xF7E9EF, dark: 0x3C2A42)], startPoint: .top, endPoint: .bottom)
                .frame(height: layout.size.height - layout.sill - 8)
            // The front edge, then the page begins.
            LinearGradient(colors: [Color(light: 0xE3CCD7, dark: 0x2A1C2F), Theme.page], startPoint: .top, endPoint: .bottom).frame(height: 8)
        }
        .offset(y: layout.sill)
    }
}

nonisolated private struct Hill: Shape {
    let height: CGFloat
    let phase: CGFloat

    func path(in box: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: box.maxY))
        for step in 0...40 {
            let t = CGFloat(step) / 40
            path.addLine(to: CGPoint(x: t * box.width, y: box.maxY - box.height * height * (0.62 + 0.38 * sin(t * 4.4 + phase))))
        }
        path.addLine(to: CGPoint(x: box.maxX, y: box.maxY))
        path.closeSubpath()
        return path
    }
}
