import SwiftData
import SwiftUI

/// Training a command on one stage: Biscuit shows each step, then does the command over and over while a
/// three-minute timer runs. "Got it!" clicks and tosses a treat into his bowl; "Not yet" only counts.
/// Leaving early asks first. The session is saved with its time and success rate.
struct TrainerView: View {
    let command: Command
    let isMastered: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage: TrainerStage = .step(0)
    @State private var lastStep = 0
    @State private var forward = true
    @State private var clock = SessionClock(length: 180)
    @State private var successes = 0
    @State private var attempts = 0
    @State private var confirmsLeave = false
    /// The timer waits while the question is open.
    @State private var goesOn = false
    @State private var gate = TurnGate()
    @State private var turns = 0
    @State private var clicks = 0
    @State private var saved: TrainingSession?
    @State private var markMastered = false
    @State private var click = ClickSound()

    private var pose: MascotPose {
        switch stage {
        case .step(let index): command.steps[index].pose ?? command.pose
        case .timer: clock.isRunning ? command.pose : .stay
        case .summary: .celebrate
        }
    }

    private var place: Double {
        let step = switch stage {
        case .step(let index): index
        case .timer: command.steps.count
        case .summary: command.steps.count + 1
        }
        return scene == .home || scene == .park ? 0.2 + 0.15 * Double(step) : 0.5
    }

    private var scene: SceneArt { command.pose.scene }

    var body: some View {
        ReaderLayout(scene: scene, place: place, pose: pose, page: stage, forward: forward, isBig: stage == .summary,
                     x: stage == .timer ? 0.42 : 0.5) {
            HStack {
                ChromeButton(symbol: "chevron.down", label: "Close", action: close)
                Spacer()
                Text(command.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(height: Theme.Size.chrome)
                    .background(Theme.surface.opacity(0.92), in: .capsule)
                Spacer()
                ChromeButton(symbol: "hand.tap", label: "Click") {
                    click.play()
                    clicks += 1
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        } prop: {
            if stage == .timer {
                TreatBowl(treats: successes)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, Theme.Spacing.section)
                    .transition(.move(edge: .trailing))
            }
        } words: {
            words
        } foot: {
            foot
        }
        .sensoryFeedback(.selection, trigger: turns)
        .sensoryFeedback(.impact(weight: .light), trigger: attempts)
        .sensoryFeedback(.impact(weight: .medium), trigger: clicks)
        .sensoryFeedback(.success, trigger: clock.isFinished)
        .centeredCard(isPresented: $confirmsLeave) {
            LeaveTrainingCard(
                onKeep: {
                    confirmsLeave = false
                    if goesOn { clock.start() }
                },
                onFinish: {
                    confirmsLeave = false
                    finish()
                },
                onLeave: {
                    confirmsLeave = false
                    // Lets the card leave before the whole cover goes.
                    Task {
                        try? await Task.sleep(for: .seconds(0.3))
                        dismiss()
                    }
                }
            )
        }
        .onChange(of: clock.isFinished) { _, done in if done { finish() } }
    }

    @ViewBuilder private var words: some View {
        switch stage {
        case .step(let index):
            let step = command.steps[index]
            ReaderWords(kicker: "Step \(index + 1) of \(command.steps.count)", title: step.title, text: step.text, tip: step.tip) { EmptyView() }
        case .timer:
            TimerPanel(clock: clock, successes: successes, attempts: attempts,
                       onGotIt: { click.play(); successes += 1; attempts += 1 },
                       onNotYet: { attempts += 1 })
        case .summary:
            TrainingSummary(command: command, seconds: saved?.seconds ?? 0, successes: successes, attempts: attempts,
                            isMastered: isMastered, markMastered: $markMastered)
        }
    }

    @ViewBuilder private var foot: some View {
        switch stage {
        case .step(let index):
            HStack(spacing: Theme.Spacing.sm) {
                if index > 0 { BackDisc(label: "Previous step") { go(.step(index - 1), forward: false) } }
                PrimaryButton(title: index < command.steps.count - 1 ? "Next" : clock.elapsed > 0 ? "Back to the timer" : "Start the timer") {
                    guard gate.opens() else { return }
                    if index < command.steps.count - 1 { go(.step(index + 1)) } else { startTimer() }
                }
            }
            // On every step, so "Next" does not move; hidden on the last one, whose button does the same.
            LinkButton(title: clock.elapsed > 0 ? "Back to the timer" : "Skip to the timer", action: startTimer)
                .opacity(index < command.steps.count - 1 ? 1 : 0)
                .disabled(index == command.steps.count - 1)
                .accessibilityHidden(index == command.steps.count - 1)
        case .timer:
            HStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: clock.isRunning ? "Pause" : "Resume", symbol: clock.isRunning ? "pause.fill" : "play.fill",
                              fill: clock.isRunning ? Theme.surface : Theme.accent, ink: clock.isRunning ? Theme.ink : Theme.onAccent) {
                    withAnimation(Motion.quick) { if clock.isRunning { clock.pause() } else { clock.start() } }
                }
                PrimaryButton(title: "Finish", fill: Theme.surface, ink: Theme.ink, action: finish)
            }
            LinkButton(title: "Read the steps again") {
                clock.pause()
                go(.step(lastStep), forward: false)
            }
        case .summary:
            PrimaryButton(title: "Done", action: leaveSummary)
        }
    }

    private func go(_ next: TrainerStage, forward: Bool = true) {
        self.forward = forward
        turns += 1
        if case .step(let index) = next { lastStep = index }
        withAnimation(Motion.reduced(Motion.stage, reduceMotion: reduceMotion)) { stage = next }
    }

    private func startTimer() {
        go(.timer)
        clock.start()
    }

    private func close() {
        if stage == .summary {
            leaveSummary()
        } else if clock.elapsed > 0 {
            goesOn = clock.isRunning
            clock.pause()
            confirmsLeave = true
        } else {
            dismiss()
        }
    }

    private func leaveSummary() {
        if markMastered { context.setMastered(command.id, true) }
        dismiss()
    }

    private func finish() {
        guard saved == nil else { return }
        clock.pause()
        // Nothing was tried yet: there is no session to keep.
        guard attempts > 0 || clock.elapsed >= 5 else {
            dismiss()
            return
        }
        let session = TrainingSession(commandID: command.id, seconds: Int(clock.elapsed), successes: successes, attempts: attempts)
        context.insert(session)
        try? context.save()
        saved = session
        markMastered = !isMastered && attempts >= 5 && Double(successes) / Double(attempts) >= 0.8
        go(.summary)
    }
}
