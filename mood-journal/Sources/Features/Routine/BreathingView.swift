import SwiftData
import SwiftUI

/// Mindful Breathing: pick a pattern and a length, then follow the water as it rises and falls under
/// Pip. The sky goes from dusk to dawn over the session. Pausing, or leaving the app, starts the
/// present breath again. Finishing ticks the routine task and counts for the streak. Under Reduce
/// Motion the water stays still and only the words, the drops and the light change.
struct BreathingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @AppStorage(BreathingView.patternKey) private var patternID = BreathingConfig.patterns[0].id
    @AppStorage(BreathingView.minutesKey) private var minutes = BreathingConfig.minutes[0]
    let task: RoutineTask?
    let day: Date

    static let patternKey = "breathing.pattern"
    static let minutesKey = "breathing.minutes"

    @State private var stage = Stage.setup
    @State private var breaths = 0
    @State private var phase: BreathPhase?
    @State private var secondsLeft = 0
    /// 0 is the end of a breath out, 1 is the top of a breath in.
    @State private var fullness = 0.4

    private enum Stage { case setup, running, paused, finished }

    private var pattern: BreathPattern { BreathingConfig.pattern(patternID) }
    private var total: Int { pattern.breaths(minutes: minutes) }

    var body: some View {
        page
            .animation(Motion.melt, value: stage)
            .sensoryFeedback(.impact(weight: .light), trigger: secondsLeft) { _, _ in secondsLeft == phase?.seconds }
            .sensoryFeedback(.success, trigger: stage) { _, now in now == .finished }
            .task(id: stage) { if stage == .running { await run() } }
            .onChange(of: scenePhase) { _, now in
                if now != .active && stage == .running { pause() }
            }
            .onChange(of: stage) { _, now in UIApplication.shared.isIdleTimerDisabled = now == .running }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var page: some View {
        ZStack(alignment: .top) {
            TideScene(fullness: reduceMotion ? 0.5 : fullness, dawn: dawn, resting: stage == .running ? 0 : 1, isStill: reduceMotion)
                .animation(Motion.respecting(reduceMotion, Motion.settle), value: stage)
                .animation(Motion.settle, value: breaths)
            VStack(spacing: 0) {
                HStack {
                    CircleIconButton(symbol: "xmark", label: "Close", fill: Theme.card.opacity(0.7)) { dismiss() }
                    Spacer()
                }
                words
                    .padding(.top, Theme.Spacing.xs)
                Spacer(minLength: 0)
                ZStack(alignment: .bottom) { controls }
                    .dynamicTypeSize(...Theme.Size.fixedControlType)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
    }

    /// The part of the session that is done. The last breath brings the whole sun up.
    private var dawn: Double { stage == .finished ? 1 : Double(breaths) / Double(total) }

    private var words: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                Text(headline)
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.ink)
                    .id(headline)
                    .transition(InkTransition(characters: headline.count))
            }
            .animation(Motion.quick, value: headline)
            if stage == .running, let phase {
                BreathDrops(total: phase.seconds, left: secondsLeft)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .transition(MeltTransition())
            }
            ZStack {
                Text(caption)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink.opacity(0.75))
                    .monospacedDigit()
                    .id(caption)
                    .transition(InkTransition(characters: caption.count))
            }
            .animation(Motion.quick, value: caption)
        }
        .multilineTextAlignment(.center)
        .dynamicTypeSize(...Theme.Size.pinnedPageType)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(headline). \(caption)")
    }

    @ViewBuilder
    private var controls: some View {
        switch stage {
        case .setup:
            VStack(spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(BreathingConfig.patterns) { option in
                        Chip(title: option.title, isOn: option.id == pattern.id, style: .card) { patternID = option.id }
                    }
                }
                SegmentToggle(options: BreathingConfig.minutes.map { (value: $0, title: "\($0) min") },
                              selection: $minutes, uppercase: false)
                    .frame(maxWidth: Theme.Size.segmentWidth)
                PrimaryButton(title: "Start") { stage = .running }
                Text(BreathingConfig.comfort)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.ink.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .dynamicTypeSize(...Theme.Size.fixedPageType)
            .transition(SinkTransition())
        case .running:
            Button(action: pause) {
                Label("Pause", systemImage: "pause.fill")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.card.opacity(0.7), in: .capsule)
            }
            .buttonStyle(PressStyle())
            .transition(SinkTransition())
        case .paused:
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Continue") { stage = .running }
                Button { dismiss() } label: {
                    Text("End here")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            .transition(SinkTransition())
        case .finished:
            PrimaryButton(title: "Done") { dismiss() }
                .transition(SinkTransition())
        }
    }

    private var current: Int { min(breaths + 1, total) }

    private var headline: String {
        switch stage {
        case .setup: "Mindful Breathing"
        case .running: phase?.word ?? "Get comfortable"
        case .paused: "Paused"
        case .finished: "Well done"
        }
    }

    private var caption: String {
        switch stage {
        case .setup: "\(pattern.caption). \(total) slow breaths."
        case .running: phase == nil ? "We start in a moment" : "Breath \(current) of \(total)"
        case .paused: "Breath \(current) of \(total). Take your time."
        case .finished: "\(total) slow breaths, done."
        }
    }

    private func pause() {
        stage = .paused
        phase = nil
        withAnimation(Motion.settle) { fullness = 0.4 }
    }

    /// Leaving the `running` stage cancels this task; each wait then ends at once and it returns.
    private func run() async {
        // The water goes down first, so the first breath in has somewhere to come from.
        withAnimation(Motion.settle) { fullness = 0 }
        guard await wait(seconds: 2) else { return }
        while breaths < total {
            for next in pattern.phases {
                phase = next
                withAnimation(Motion.breath(next.seconds)) {
                    if next.kind == .breatheIn { fullness = 1 }
                    if next.kind == .breatheOut { fullness = 0 }
                }
                for second in 0..<next.seconds {
                    secondsLeft = next.seconds - second
                    guard await wait(seconds: 1) else { return }
                }
            }
            breaths += 1
        }
        finish()
    }

    private func wait(seconds: Int) async -> Bool {
        (try? await Task.sleep(for: .seconds(seconds))) != nil && !Task.isCancelled
    }

    private func finish() {
        phase = nil
        if let task {
            RoutineLogger.checkOff(task, on: day, in: context)
        } else {
            RoutineLogger.logFreeBreathing(on: day, in: context)
        }
        if DayMath.isSameDay(day, .now) { model.recordActivity() }
        stage = .finished
    }
}
