import SwiftData
import SwiftUI

/// Mindful Breathing: pick a pattern and a length, then follow the circle and Pip as they grow and
/// shrink. A ring counts the session. Pausing, or leaving the app, starts the present breath again.
/// Finishing ticks the routine task and counts for the streak. Under Reduce Motion only the words
/// and the ring change.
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
    @State private var expanded = false

    private enum Stage { case setup, running, paused, finished }

    private var pattern: BreathPattern { BreathingConfig.pattern(patternID) }
    private var total: Int { pattern.breaths(minutes: minutes) }

    var body: some View {
        page
            .animation(Motion.card, value: stage)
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
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                CircleIconButton(symbol: "xmark", label: "Close") { dismiss() }
                Spacer()
            }
            Spacer(minLength: 0)
            guide
            words
            Spacer(minLength: 0)
            controls
        }
        .padding(Theme.Spacing.gutter)
        .paperBackground()
    }

    private var words: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(headline)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            Text(caption)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
        }
        .multilineTextAlignment(.center)
        .animation(Motion.quick, value: headline)
        .accessibilityElement(children: .combine)
    }

    /// The circle, Pip and the session ring.
    private var guide: some View {
        let scale: CGFloat = reduceMotion ? 0.8 : expanded ? 1 : 0.55
        return ZStack {
            Circle().fill(Theme.Tint.sky)
            Circle()
                .fill(Theme.Tint.skyInk.opacity(0.28))
                .scaleEffect(scale)
            Image("pip-rest")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.breath * 0.42)
                .scaleEffect(reduceMotion ? 1 : expanded ? 1.12 : 0.88)
            Circle().stroke(Theme.hairline, lineWidth: Theme.Size.breathRing)
            Circle()
                .trim(from: 0, to: Double(breaths) / Double(total))
                .stroke(Theme.Tint.skyInk, style: StrokeStyle(lineWidth: Theme.Size.breathRing, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.fill, value: breaths)
        }
        .frame(maxWidth: Theme.Size.breath, maxHeight: Theme.Size.breath)
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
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
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
        case .running:
            QuietButton(title: "Pause", action: pause)
        case .paused:
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Continue") { stage = .running }
                QuietButton(title: "End here") { dismiss() }
            }
        case .finished:
            PrimaryButton(title: "Done") { dismiss() }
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
        case .running: phase == nil ? "We start in a moment" : "\(secondsLeft), breath \(current) of \(total)"
        case .paused: "Breath \(current) of \(total). Take your time."
        case .finished: "\(total) slow breaths, done."
        }
    }

    private func pause() {
        stage = .paused
        phase = nil
        withAnimation(Motion.respecting(reduceMotion, Motion.screen)) { expanded = false }
    }

    /// Leaving the `running` stage cancels this task; each wait then ends at once and it returns.
    private func run() async {
        guard await wait(seconds: 1) else { return }
        while breaths < total {
            for next in pattern.phases {
                phase = next
                withAnimation(Motion.respecting(reduceMotion, Motion.breath(next.seconds))) {
                    if next.kind == .breatheIn { expanded = true }
                    if next.kind == .breatheOut { expanded = false }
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
