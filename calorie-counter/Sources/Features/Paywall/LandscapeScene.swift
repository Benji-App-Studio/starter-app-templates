import SwiftUI

/// Rolling hills, a setting sun and round trees, drawn in code so it follows light and dark.
/// Berry stands on the left hill.
struct LandscapeScene: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            ZStack(alignment: .bottom) {
                Ellipse().fill(Theme.sky.opacity(0.25)).frame(width: w * 0.9, height: h * 0.7).offset(x: -w * 0.3, y: h * 0.25)
                Ellipse().fill(Theme.sky.opacity(0.18)).frame(width: w, height: h * 0.8).offset(x: w * 0.35, y: h * 0.3)
                Circle()
                    .fill(Color(light: 0xF6B17E, dark: 0xE89A62))
                    .frame(width: w * 0.22)
                    .shadow(color: Color(light: 0xF6B17E, dark: 0xE89A62).opacity(0.5), radius: 30)
                    .offset(x: w * 0.12, y: -h * 0.22)
                Ellipse().fill(hill).frame(width: w * 1.1, height: h * 0.55).offset(x: w * 0.3, y: h * 0.2)
                Ellipse().fill(hill).frame(width: w * 0.9, height: h * 0.6).offset(x: -w * 0.35, y: h * 0.22)
                tree.offset(x: -w * 0.42, y: -h * 0.28)
                tree.scaleEffect(0.8).offset(x: w * 0.4, y: -h * 0.22)
                Art("berry-wave", height: h * 0.42)
                    .offset(x: -w * 0.2, y: -h * 0.26)
            }
            .frame(width: w, height: h)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    private var hill: Color { scheme == .dark ? Color(white: 0.2) : .white }

    private var tree: some View {
        VStack(spacing: -4) {
            Circle().fill(Theme.leaf).frame(width: 34)
            Capsule().fill(Theme.sunny).frame(width: 5, height: 18)
        }
    }
}
