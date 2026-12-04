import SwiftData
import SwiftUI

/// Mindful Breathing: a circle that grows as you breathe in and shrinks as you breathe out, for six
/// slow breaths. Finishing ticks the routine task. Under Reduce Motion only the words change.
struct BreathingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(ToastCenter.self) private var toasts
    let task: RoutineTask?

    @State private var inhaling = false
    @State private var breaths = 0
    @State private var running = false

    private let total = 6

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack {
                CircleIconButton(symbol: "xmark", label: "Close") { dismiss() }
                Spacer()
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(Theme.Tint.sky)
                    .frame(width: 260, height: 260)
                Circle()
                    .fill(Theme.Tint.skyInk.opacity(0.35))
                    .frame(width: 260, height: 260)
                    .scaleEffect(reduceMotion ? 0.8 : (inhaling ? 1 : 0.45))
                Text(headline)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.Tint.skyInk)
                    .contentTransition(.opacity)
            }
            .accessibilityElement(children: .combine)
            Text(caption)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .contentTransition(.numericText())
            Spacer()
            if finished {
                PrimaryButton(title: "Done", action: finish)
            } else if !running {
                PrimaryButton(title: "Start") { running = true }
            } else {
                QuietButton(title: "Stop") { dismiss() }
            }
        }
        .padding(Theme.Spacing.gutter)
        .paperBackground()
        .sensoryFeedback(.impact(weight: .light), trigger: inhaling)
        .task(id: running) {
            guard running else { return }
            while breaths < total && !Task.isCancelled {
                withAnimation(Motion.respecting(reduceMotion, .smooth(duration: Motion.breathSeconds))) { inhaling = true }
                try? await Task.sleep(for: .seconds(Motion.breathSeconds))
                withAnimation(Motion.respecting(reduceMotion, .smooth(duration: Motion.breathSeconds))) { inhaling = false }
                try? await Task.sleep(for: .seconds(Motion.breathSeconds))
                breaths += 1
            }
            running = false
        }
    }

    private var finished: Bool { breaths >= total }

    private var headline: String {
        if finished { return "Well done" }
        return running ? (inhaling ? "Breathe in" : "Breathe out") : "Ready?"
    }

    private var caption: String {
        if finished { return "Six slow breaths, done." }
        return running ? "Breath \(min(breaths + 1, total)) of \(total)" : "Six slow breaths, about a minute."
    }

    private func finish() {
        if let task {
            RoutineLogger.checkOff(task, in: context)
            model.recordActivity()
        }
        toasts.show("Nicely done")
        dismiss()
    }
}
