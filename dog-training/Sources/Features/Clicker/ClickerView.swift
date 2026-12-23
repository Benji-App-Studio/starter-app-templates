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
    private let sound = ClickSound()

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack {
                ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() }
                Spacer()
                Button { showsTip = true } label: {
                    Image(systemName: "info.circle")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("How to use the clicker")
            }
            .padding(.horizontal, Theme.Spacing.xs)
            Text("Clicker")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: click) {
                ZStack {
                    Circle().fill(Theme.mint)
                    Circle().fill(Theme.caramel).padding(Theme.Spacing.xl)
                        .scaleEffect(pressed && !reduceMotion ? Theme.Press.clickerScale : 1)
                    Text("CLICK")
                        .font(Theme.Typeface.title.weight(.heavy))
                        .foregroundStyle(Theme.onCaramel)
                }
                .frame(width: Theme.Size.clicker, height: Theme.Size.clicker)
                .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel("Click")
            .accessibilityHint("Plays the clicker sound")
            Text(clicks == 0 ? "Click, then treat." : "\(clicks) \(clicks == 1 ? "click" : "clicks"). Every click earns a treat.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .contentTransition(.numericText())
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .background(Theme.background.ignoresSafeArea())
        .sensoryFeedback(.impact(weight: .heavy), trigger: clicks)
        .sheet(isPresented: $showsTip, onDismiss: { model.clickerTipSeen = true }) { ClickerTip() }
        .onAppear { if !model.clickerTipSeen { showsTip = true } }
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
