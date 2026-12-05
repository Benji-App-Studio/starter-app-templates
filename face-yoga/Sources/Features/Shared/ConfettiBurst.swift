import SwiftUI

/// Small paper pieces that fly out once from the centre and fade. Drawn only when motion is
/// allowed. Used for the onboarding celebration and a finished routine.
struct ConfettiBurst: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flown = false

    private static let pieces = 18
    private static let colors: [Color] = [Theme.accent, Theme.sage, Theme.gold, Tint.blush.ink, Tint.sky.ink]

    var body: some View {
        GeometryReader { proxy in
            let radius = min(proxy.size.width, proxy.size.height) / 2
            ForEach(0..<Self.pieces, id: \.self) { index in
                let angle = Double(index) / Double(Self.pieces) * 2 * .pi
                let reach = radius * (index.isMultiple(of: 2) ? 1 : 0.72)
                RoundedRectangle(cornerRadius: 2)
                    .fill(Self.colors[index % Self.colors.count])
                    .frame(width: 8, height: 12)
                    .rotationEffect(.degrees(flown ? Double(index) * 47 : 0))
                    .offset(x: flown ? cos(angle) * reach : 0, y: flown ? sin(angle) * reach : 0)
                    .opacity(flown ? 0 : 1)
                    .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
        }
        .opacity(reduceMotion ? 0 : 1)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.4)) { flown = true }
        }
    }
}
