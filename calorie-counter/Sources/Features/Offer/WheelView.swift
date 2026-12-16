import SwiftUI

/// "Get a better deal": the person spins twice. The first spin always lands on 10%, the second on the
/// gift, which unlocks the yearly plan at the offer price. No close button, as in the reference.
struct WheelView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var rotation = 0.0
    @State private var spins = 0
    @State private var spinning = false
    @State private var showsSpinAgain = false
    @State private var won = false

    private var discount: Int { OfferMath.discountPercent(store: store) }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ZStack {
                Art("offer-ribbon", height: 80)
                Text("Get a better deal")
                    .font(Theme.Typeface.lead.weight(.bold))
                    .foregroundStyle(.white)
                    .offset(y: -4)
            }
            .padding(.top, Theme.Spacing.xl)
            Text("Try your luck to \(Text("save up to \(discount)%").foregroundStyle(Theme.accent)) forever!")
                .font(Theme.Typeface.lead.weight(.bold))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            ZStack(alignment: .top) {
                DiscountWheel(rotation: rotation)
                WheelPointer()
                    .fill(Theme.button)
                    .overlay(alignment: .top) {
                        Circle().fill(.white).frame(width: 9, height: 9).padding(.top, 7)
                    }
                    .frame(width: 24, height: 50)
                    .shadow(color: Theme.ink.opacity(0.2), radius: 3, y: 2)
                    .offset(y: -22)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                Theme.skyTint
                SunRays()
            }
            .ignoresSafeArea()
        }
        .overlay { if won { Confetti() } }
        .safeAreaInset(edge: .bottom) {
            Button(spins == 0 ? "Spin the wheel" : "Spin again", action: spin)
                .buttonStyle(.primary)
                .disabled(spinning || won)
                .opacity(won ? 0 : 1)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .sheet(isPresented: $showsSpinAgain) {
            VStack(spacing: Theme.Spacing.md) {
                Text("\u{1F929} It's not over yet!")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(Theme.ink)
                Text("10% off is already great, but who knows? Your next spin might bring even more luck!")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.body)
                    .multilineTextAlignment(.center)
                Button("Spin Again") {
                    showsSpinAgain = false
                    Task {
                        try? await Task.sleep(for: .milliseconds(350))
                        spin()
                    }
                }
                .buttonStyle(.primary)
            }
            .padding(Theme.Spacing.lg)
            .presentationDetents([.height(280), .medium])
            .presentationCornerRadius(Theme.Radius.panel)
            .interactiveDismissDisabled()
        }
        .sensoryFeedback(.success, trigger: won)
        .accessibilityElement(children: .contain)
    }

    private func spin() {
        guard !spinning else { return }
        spinning = true
        let target = spins == 0 ? WheelSegment.tenPercent : WheelSegment.gift
        let restAngle = (360 - Double(target) * 45).truncatingRemainder(dividingBy: 360)
        let current = rotation.truncatingRemainder(dividingBy: 360)
        let extra = (restAngle - current + 360).truncatingRemainder(dividingBy: 360)
        let turns = reduceMotion ? 0.0 : 5 * 360
        let duration = reduceMotion ? 0.6 : 4.2
        withAnimation(reduceMotion ? .smooth(duration: duration) : .timingCurve(0.15, 0.85, 0.25, 1, duration: duration)) {
            rotation += turns + (extra == 0 ? 360 : extra)
        }
        Task {
            try? await Task.sleep(for: .seconds(duration + 0.2))
            spins += 1
            spinning = false
            if target == WheelSegment.gift {
                won = true
                model.startOfferIfNeeded()
                try? await Task.sleep(for: .seconds(1.8))
                model.funnel = .offer
            } else {
                showsSpinAgain = true
            }
        }
    }
}
