import SwiftUI

/// The breath test: breathe in fully, then press and hold the circle while breathing out as slowly
/// as you can. Letting go stops the timer. Used in onboarding and from Progress.
struct BreathTestPanel: View {
    @Binding var stage: TestStage
    var onSkip: (() -> Void)?
    let onResult: (Double) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pressedAt: Date?
    @State private var tooShort = false
    @State private var filled = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            switch stage {
            case .intro:
                Image(systemName: "lungs.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Theme.Dusk.coral)
                    .accessibilityHidden(true)
                StepText(emphasis: "A quick breath test",
                         detail: "It times one slow breath out. Sit comfortably. It takes about half a minute.")
                if let onSkip {
                    TextLink(title: "Skip the test", action: onSkip)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.Dusk.secondary)
                }
            case .inhale:
                ZStack {
                    Circle()
                        .fill(Theme.Dusk.card)
                    Circle()
                        .fill(RadialGradient(colors: [Theme.Dusk.peach, Theme.Dusk.coral], center: .center,
                                             startRadius: 0, endRadius: 90))
                        .scaleEffect(reduceMotion ? 0.8 : (filled ? 0.95 : 0.4))
                        .opacity(reduceMotion ? (filled ? 1 : 0.4) : 1)
                }
                .frame(width: 180, height: 180)
                .accessibilityHidden(true)
                StepText(emphasis: "Breathe in fully", detail: "Fill up slowly through your nose.")
            case .ready, .timing:
                timer
                Text(stage == .timing ? "Breathe out as slowly as you can. Let go when you run out."
                                      : tooShort ? "That was very short. Breathe in, then hold the circle for your whole breath out."
                                                 : "Now press and hold the circle while you breathe out.")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.Dusk.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                HoldButton(symbol: "hand.point.up.left", caption: "Hold here") {
                    pressedAt = .now
                    tooShort = false
                    stage = .timing
                } onRelease: {
                    let seconds = pressedAt.map { Date.now.timeIntervalSince($0) } ?? 0
                    pressedAt = nil
                    if seconds < 0.8 {
                        tooShort = true
                        stage = .ready
                    } else {
                        onResult(seconds)
                    }
                }
            }
        }
        .sensoryFeedback(.warning, trigger: tooShort) { _, new in new }
        .task(id: stage) {
            guard stage == .inhale else { return }
            filled = false
            withAnimation(.smooth(duration: 3)) { filled = true }
            try? await Task.sleep(for: .seconds(3))
            if stage == .inhale { stage = .ready }
        }
    }

    private var timer: some View {
        TimelineView(.periodic(from: .now, by: 0.1)) { context in
            let seconds = pressedAt.map { context.date.timeIntervalSince($0) } ?? 0
            VStack(spacing: 0) {
                Text(Formats.seconds(seconds))
                    .font(.system(size: 72, weight: .bold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText(value: seconds))
                Text("seconds")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.Dusk.secondary)
            }
            .foregroundStyle(Theme.Dusk.ink)
            .accessibilityElement(children: .combine)
        }
    }
}
