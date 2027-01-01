import SwiftUI

/// The first thing anyone sees: an envelope lands, opens, and a card with the name of the app comes out
/// of it.
struct WelcomeStep: View {
    let begin: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @State private var landed = false
    @State private var flap = -1.0
    @State private var rise = 0.0
    @State private var written = 0.0
    @State private var speaks = false

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width - Theme.Spacing.gutter * 2, proxy.size.height * 0.52, 360)
            VStack(spacing: 0) {
                Spacer(minLength: side * 0.16)
                EnvelopeView(tint: Theme.accent, level: 0, flap: flap) { card(side: side) }
                    .frame(width: side, height: side)
                    .rotationEffect(.degrees(landed ? 0 : -8))
                    .offset(y: landed ? 0 : -proxy.size.height)
                Spacer(minLength: Theme.Spacing.md)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("Your money, in paper envelopes")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("You see what is left in each one before you spend it.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .offset(y: speaks || reduceMotion ? 0 : 24)
                .opacity(speaks ? 1 : 0)
                Spacer(minLength: Theme.Spacing.md)
                PrimaryButton(title: "Fill the first ones", action: begin)
                    .padding(.bottom, Theme.Spacing.sm)
                    .offset(y: speaks || reduceMotion ? 0 : 120)
                    .opacity(reduceMotion && !speaks ? 0 : 1)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear(perform: play)
        .sensoryFeedback(.impact(weight: .medium), trigger: landed) { _, _ in model.haptics }
    }

    private func card(side: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: side * 0.025, style: .continuous)
            .fill(Theme.card)
            .overlay {
                RoundedRectangle(cornerRadius: side * 0.015, style: .continuous)
                    .strokeBorder(Theme.accent.opacity(0.35), lineWidth: 1)
                    .padding(side * 0.022)
            }
            .overlay(alignment: .topTrailing) {
                Image(decorative: "Sprig")
                    .resizable()
                    .scaledToFit()
                    .frame(height: side * 0.36)
                    .rotationEffect(.degrees(14))
                    .offset(x: side * 0.05, y: -side * 0.05)
            }
            .overlay(alignment: .top) {
                Text(AppConfig.name)
                    .font(.custom("MrsSaintDelafield-Regular", fixedSize: side * 0.235))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, side * 0.08)
                    .padding(.vertical, side * 0.02)
                    .mask { WrittenMask(progress: written) }
                    .offset(x: -side * 0.05, y: side * 0.03)
            }
            .shadow(color: Theme.shadow, radius: 5, y: 1)
            .frame(width: side * 0.84, height: side * 0.52)
            .position(x: side / 2, y: side * (0.68 - 0.4 * rise))
    }

    private func play() {
        guard !speaks else { return }
        guard !reduceMotion else {
            landed = true
            flap = 1
            rise = 1
            written = 1
            withAnimation(Motion.fade) { speaks = true }
            return
        }
        withAnimation(.spring(duration: 0.7, bounce: 0.22).delay(0.2)) { landed = true }
        withAnimation(Motion.flap.delay(0.85)) { flap = 1 }
        withAnimation(.spring(duration: 0.8, bounce: 0.16).delay(1.15)) { rise = 1 }
        withAnimation(.easeInOut(duration: 0.9).delay(1.6)) { written = 1 }
        withAnimation(.smooth(duration: 0.5).delay(1.5)) { speaks = true }
    }
}
