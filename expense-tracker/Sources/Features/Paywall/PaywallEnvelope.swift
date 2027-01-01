import SwiftUI

/// The envelope of the price page. Its three cards come up one after the other, the one that was asked
/// for the highest. After the purchase they go in, the flap shuts and the wax is pressed on.
struct PaywallEnvelope: View {
    let feature: PremiumFeature
    let isSealed: Bool

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var rises: [Double] = [0, 0, 0]
    @State private var flap = -1.0
    @State private var pressed = 0.0

    var body: some View {
        EnvelopeView(tint: Theme.accent, level: 0, flap: flap) {
            GeometryReader { proxy in
                let side = proxy.size.width
                ForEach(Array(PaywallConfig.benefits.prefix(3).enumerated()), id: \.element.id) { index, benefit in
                    card(benefit, side: side)
                        .rotationEffect(.degrees([-11, 10, 0][index] * rises[index]))
                        .position(x: side * (0.5 + [-0.25, 0.25, 0][index] * rises[index]),
                                  y: side * (0.64 - ([0.28, 0.28, 0.33][index] + (benefit.feature == feature ? 0.06 : 0)) * rises[index]))
                }
            }
        }
        .overlay {
            GeometryReader { proxy in
                WaxSeal(pressed: pressed)
                    .frame(width: proxy.size.width * 0.24)
                    .position(x: proxy.size.width / 2, y: proxy.size.width * 0.68)
            }
        }
        .onAppear(perform: open)
        .onChange(of: isSealed) { _, sealed in if sealed { seal() } }
        .sensoryFeedback(.impact(weight: .heavy), trigger: pressed) { _, new in new == 1 && model.haptics }
        .accessibilityHidden(true)
    }

    private func card(_ benefit: PaywallConfig.Benefit, side: CGFloat) -> some View {
        let tint = Theme.color(benefit.colorIndex)
        return RoundedRectangle(cornerRadius: side * 0.035, style: .continuous)
            .fill(Theme.envelope(tint))
            .overlay { RoundedRectangle(cornerRadius: side * 0.035, style: .continuous).strokeBorder(tint.opacity(0.5), lineWidth: 0.8) }
            .overlay(alignment: .top) {
                CategoryDisc(symbol: benefit.symbol, colorIndex: benefit.colorIndex, size: side * 0.17)
                    .padding(.top, side * 0.05)
            }
            .shadow(color: Theme.shadow, radius: 3, y: 1)
            .frame(width: side * 0.36, height: side * 0.46)
    }

    private func open() {
        guard !reduceMotion else {
            flap = 1
            rises = [1, 1, 1]
            return
        }
        withAnimation(Motion.flap.delay(0.3)) { flap = 1 }
        for index in rises.indices {
            withAnimation(.spring(duration: 0.75, bounce: 0.25).delay(0.5 + Double(index) * 0.13)) { rises[index] = 1 }
        }
    }

    private func seal() {
        guard !reduceMotion else {
            withAnimation(Motion.fade) { rises = [0, 0, 0]; flap = -1; pressed = 1 }
            return
        }
        withAnimation(.smooth(duration: 0.4)) { rises = [0, 0, 0] }
        withAnimation(Motion.flap.delay(0.28)) { flap = -1 } completion: {
            withAnimation(.timingCurve(0.6, 0, 0.9, 0.6, duration: 0.26)) { pressed = 1 }
        }
    }
}
