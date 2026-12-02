import SwiftData
import SwiftUI

/// Full screen while a craving lasts: what set it off, a minute of slow breathing, then log it.
struct CravingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let attempt: Attempt?
    @State private var stage = CravingStage.trigger
    @State private var trigger: String?
    @State private var elapsed = 0
    @State private var breathedSeconds = 0
    @State private var finishedRounds = 0
    @State private var logged = false
    @State private var saveFailed = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                IconButton(title: "Close", systemImage: "xmark", action: close)
            }
            .padding(.horizontal, Theme.Spacing.xs)

            ZStack {
                switch stage {
                case .trigger:
                    TriggerStep(selection: trigger, onSelect: toggleTrigger)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                case .breathing:
                    BreathingStep(clock: BreathingClock(elapsed: elapsed))
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                case .done:
                    CravingDoneStep()
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if saveFailed {
                FieldMessage(text: CounterStore.saveFailedMessage, isProblem: true)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
            }
            CravingActions(stage: stage, isSaving: logged, onBreathe: startBreathing, onLog: logPassed, onStop: stopBreathing)
        }
        .background(Theme.background)
        .task(id: stage) { await runBreathing() }
        .sensoryFeedback(.success, trigger: finishedRounds)
        .sensoryFeedback(.success, trigger: logged) { _, new in new }
    }

    private func toggleTrigger(_ id: String) {
        trigger = trigger == id ? nil : id
    }

    private func startBreathing() {
        elapsed = 0
        withAnimation(Motion.step) { stage = .breathing }
    }

    private func stopBreathing() {
        breathedSeconds += elapsed
        withAnimation(Motion.step) { stage = .done }
    }

    /// Ticks once a second while breathing; after four rounds the minute counts and the screen moves on.
    private func runBreathing() async {
        guard stage == .breathing else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled, stage == .breathing else { return }
            elapsed += 1
            if elapsed >= BreathingClock.totalSeconds {
                breathedSeconds += BreathingClock.totalSeconds
                finishedRounds += 1
                withAnimation(Motion.step) { stage = .done }
                return
            }
        }
    }

    /// "It passed" logs the seconds breathed; "Just log it" logs the craving with none.
    private func logPassed() {
        guard let attempt, !logged else {
            dismiss()
            return
        }
        do {
            try CounterStore.logCraving(trigger: trigger, breathingSeconds: stage == .done ? breathedSeconds : 0, attempt: attempt, in: context)
            logged = true
            dismiss()
        } catch {
            saveFailed = true
        }
    }

    private func close() {
        dismiss()
    }
}
