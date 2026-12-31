import SwiftUI

/// The clicker: a big round button that clicks with a firm tap you can feel, a count of clicks
/// this session and a reminder of the rule. The first time it opens it explains how to charge it.
struct ClickerView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var clicks = 0
    @State private var pressed = false
    @State private var showsTip = false
    @State private var sound = ClickSound()

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() }
                Text("Clicker")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
                ChromeButton(symbol: "info", label: "How to use the clicker") { showsTip = true }
            }
            .padding(.horizontal, Theme.Spacing.xs)
            Spacer(minLength: 0)
            Mascot(pose: .clicker, size: Theme.Size.courseHeroArt, moves: true)
                .padding(.bottom, -Theme.Spacing.section)
            Button(action: click) {
                ZStack {
                    Capsule().fill(Theme.mintEdge).offset(y: 8)
                    Capsule().fill(Theme.mint)
                    // The metal tongue of a clicker, bent in while it is pressed.
                    Capsule()
                        .fill(LinearGradient(colors: [Theme.caramelSoft, Theme.caramel], startPoint: pressed ? .bottom : .top, endPoint: pressed ? .top : .bottom))
                        .padding(Theme.Spacing.xl)
                        .offset(y: pressed && !reduceMotion ? 5 : 0)
                        .shadow(color: .black.opacity(pressed ? 0.05 : 0.22), radius: pressed ? 1 : 5, y: pressed ? 1 : 5)
                    Text("Click")
                        .font(Theme.Typeface.title.weight(.heavy))
                        .foregroundStyle(Theme.onCaramel)
                        .offset(y: pressed && !reduceMotion ? 5 : 0)
                }
                .frame(maxWidth: Theme.Size.clickerWidth)
                .frame(height: Theme.Size.clicker)
                .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel("Click")
            .accessibilityHint("Plays the clicker sound")
            Text(clicks == 0 ? "Click, then treat." : "\(clicks) \(clicks == 1 ? "click" : "clicks"). Every click earns a treat.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .contentTransition(.numericText(value: Double(clicks)))
                .motion(Motion.quick, value: clicks)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter - Theme.Spacing.xs)
        .background(Theme.background.ignoresSafeArea())
        .sensoryFeedback(.impact(weight: .heavy), trigger: clicks)
        .sheet(isPresented: $showsTip, onDismiss: { model.clickerTipSeen = true }) { ClickerTip() }
        .task {
            guard !model.clickerTipSeen else { return }
            try? await Task.sleep(for: .seconds(0.7))
            showsTip = true
        }
    }

    private func click() {
        sound.play()
        clicks += 1
        withAnimation(Motion.click) { pressed = true }
        Task {
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(Motion.click) { pressed = false }
        }
    }
}
