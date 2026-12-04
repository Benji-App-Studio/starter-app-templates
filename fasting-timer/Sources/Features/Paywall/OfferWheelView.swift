import SwiftUI

/// "Ready for an exclusive deal?" One spin of the wheel, which always lands on the offer.
struct OfferWheelView: View {
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(PurchaseStore.self) private var store
    @State private var rotation: Double = 0
    @State private var spun = false
    @State private var landed = false

    /// The prize slice shows the offer's real saving, so the wheel and the offer screen agree.
    private var slices: [String] {
        var slices = PaywallConfig.wheelSlices
        if let saving = store.plan(.offer)?.percentOff(comparedTo: store.plan(.oneMonth)) {
            slices[PaywallConfig.wheelPrize] = "\(saving)%"
        }
        return slices
    }
    private var sliceAngle: Double { 360 / Double(slices.count) }

    var body: some View {
        StepScaffold(title: landed ? "You won \(slices[PaywallConfig.wheelPrize]) off!" : "Ready for an exclusive deal?",
                     subtitle: landed ? "Your discount is saved for the next screen." : "Spin the wheel once to reveal your discount.",
                     centered: true) {
            ZStack(alignment: .top) {
                OfferWheel(slices: slices, highlighted: landed ? PaywallConfig.wheelPrize : nil)
                    .dynamicTypeSize(...Theme.illustrationTypeLimit)
                    .rotationEffect(.degrees(rotation))
                    .frame(width: 280, height: 280)
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.title)
                    .foregroundStyle(Theme.ink)
                    .offset(y: -14)
                    .accessibilityHidden(true)
            }
            .padding(.top, Theme.Spacing.md)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(landed ? "The wheel stopped on \(slices[PaywallConfig.wheelPrize]) off" : "Discount wheel")
        } footer: {
            if landed {
                PrimaryButton(title: "Claim my discount", fill: Theme.apricot, ink: Theme.onApricot, action: onNext)
            } else {
                PrimaryButton(title: spun ? "Spinning…" : "Spin", isEnabled: !spun, action: spin)
            }
        }
        .sensoryFeedback(.success, trigger: landed)
    }

    private func spin() {
        spun = true
        let target = -(Double(PaywallConfig.wheelPrize) * sliceAngle + sliceAngle / 2) + 360 * 6
        if reduceMotion {
            rotation = target
            landed = true
        } else {
            withAnimation(Motion.wheelSpin) {
                rotation = target
            } completion: {
                withAnimation(Motion.quick) { landed = true }
            }
        }
    }
}
