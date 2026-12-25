import SwiftData
import SwiftUI

/// Training a command: the illustrated steps, then a three-minute timer with Pause, Resume and
/// Finish, and two buttons to count tries ("Not yet" and "Got it!", which also clicks). Leaving
/// early asks first. The session is saved with its time and success rate.
struct TrainerView: View {
    let command: Command

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage: TrainerStage = .step(0)
    @State private var clock = SessionClock(length: 180)
    @State private var successes = 0
    @State private var attempts = 0
    @State private var confirmsLeave = false
    @State private var turns = 0
    @State private var saved: TrainingSession?
    @State private var markMastered = false
    private let click = ClickSound()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                ChromeButton(symbol: "chevron.down", label: "Close", action: close)
                Spacer()
                Text(command.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            ZStack {
                content
                    .id(stage)
                    .transition(Motion.pageTransition(forward: true, reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity)
            .clipped()
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: stage)
        .sensoryFeedback(.selection, trigger: turns)
        .sensoryFeedback(.impact(weight: .light), trigger: attempts)
        .sensoryFeedback(.success, trigger: clock.isFinished)
        .centeredCard(isPresented: $confirmsLeave) {
            LeaveTrainingCard(
                onKeep: { confirmsLeave = false },
                onFinish: {
                    confirmsLeave = false
                    finish()
                },
                onLeave: {
                    confirmsLeave = false
                    // Lets the card fade before the whole cover goes.
                    Task {
                        try? await Task.sleep(for: .seconds(0.25))
                        dismiss()
                    }
                }
            )
        }
        .onChange(of: clock.isFinished) { _, done in if done { finish() } }
    }

    @ViewBuilder private var content: some View {
        switch stage {
        case .step(let index):
            VStack(spacing: 0) {
                Text("Step \(index + 1) of \(command.steps.count)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.accent)
                PageView(page: command.steps[index])
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: Theme.Spacing.xxs) {
                    PrimaryButton(title: index == command.steps.count - 1 ? "Start training" : "Next") {
                        turns += 1
                        if index < command.steps.count - 1 { stage = .step(index + 1) } else { startTimer() }
                    }
                    // On every step, so "Next" does not move; hidden after the first.
                    LinkButton(title: "Skip to the timer", action: startTimer)
                        .opacity(index == 0 ? 1 : 0)
                        .disabled(index != 0)
                        .accessibilityHidden(index != 0)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        case .timer:
            TimerPanel(clock: clock, successes: successes, attempts: attempts,
                       onGotIt: { click.play(); successes += 1; attempts += 1 },
                       onNotYet: { attempts += 1 },
                       onInstructions: { clock.pause(); turns += 1; stage = .step(0) },
                       onFinish: finish)
        case .summary:
            TrainingSummary(command: command, seconds: saved?.seconds ?? 0, successes: successes, attempts: attempts,
                            markMastered: $markMastered) {
                if markMastered { context.insert(MasteredCommand(commandID: command.id)) }
                dismiss()
            }
        }
    }

    private func startTimer() {
        turns += 1
        stage = .timer
        clock.start()
    }

    private func close() {
        if case .timer = stage, clock.elapsed > 0 { confirmsLeave = true } else if case .summary = stage {
            dismiss()
        } else if clock.elapsed > 0 {
            confirmsLeave = true
        } else {
            dismiss()
        }
    }

    private func finish() {
        guard saved == nil else { return }
        clock.pause()
        let session = TrainingSession(commandID: command.id, seconds: Int(clock.elapsed), successes: successes, attempts: attempts)
        context.insert(session)
        saved = session
        markMastered = attempts >= 5 && Double(successes) / Double(attempts) >= 0.8
        stage = .summary
    }
}
