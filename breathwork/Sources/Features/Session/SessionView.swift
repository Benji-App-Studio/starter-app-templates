import SwiftData
import SwiftUI

/// The full-screen player: the intro (pattern, description, length, Start), the running orb, and
/// the summary. One clock (`PlayerModel`) drives everything on screen.
struct SessionView: View {
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var sessions: [BreathSession]

    @State private var player: PlayerModel
    @State private var showSounds = false
    @State private var summary: Summary?
    @State private var minutes: Int

    private struct Summary: Equatable {
        let breaths: Int
        let minutes: Int
        let streak: Int
        let total: Int
    }

    init(plan: SessionPlan, profile: Profile) {
        _player = State(initialValue: PlayerModel(plan: plan, profile: profile))
        _minutes = State(initialValue: plan.minutes)
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: profile.backdrop.colors, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .animation(Motion.step, value: profile.backdrop)
            Group {
                if let summary {
                    SessionSummary(breaths: summary.breaths, minutes: summary.minutes, streak: summary.streak,
                                   total: summary.total) { dismiss() }
                } else if player.state == .ready {
                    intro
                } else {
                    running
                }
            }
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .animation(Motion.step, value: player.state)
        .animation(Motion.step, value: summary)
        .foregroundStyle(Theme.Dusk.ink)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSounds) {
            SessionSoundSheet { player.soundscapeChanged() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { player.pause() }
        }
        .onChange(of: player.state) { _, state in
            if state == .finished { save() }
        }
        .onChange(of: player.phaseChanges) {
            guard UIAccessibility.isVoiceOverRunning, let phase = player.currentPhase else { return }
            AccessibilityNotification.Announcement(phase.title).post()
        }
        .sensoryFeedback(trigger: player.phaseChanges) { _, _ in
            profile.vibration ? .impact(weight: .medium, intensity: 0.8) : nil
        }
        .sensoryFeedback(trigger: player.pulses) { _, _ in
            profile.vibration ? .impact(flexibility: .soft, intensity: 0.35) : nil
        }
        .onDisappear { player.stop() }
    }

    // MARK: Intro

    private var intro: some View {
        VStack(spacing: 0) {
            topBar(showPattern: false)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    if let first = player.plan.segments.first?.exercise, !player.plan.isRoutine {
                        PatternBadge(exercise: first)
                    }
                    Text(player.plan.title)
                        .font(Theme.Typeface.emphasis)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text(player.plan.summary)
                        .font(Theme.Typeface.body.weight(.medium))
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                    if player.plan.isRoutine {
                        VStack(spacing: Theme.Spacing.xs) {
                            ForEach(Array(player.plan.segments.enumerated()), id: \.offset) { index, segment in
                                HStack {
                                    Text("\(index + 1). \(segment.exercise.name)")
                                    Spacer()
                                    Text(Formats.minutes(max(1, Int((segment.seconds / 60).rounded()))))
                                        .foregroundStyle(Theme.Dusk.secondary)
                                }
                                .font(Theme.Typeface.callout)
                            }
                        }
                        .padding(Theme.Spacing.md)
                        .background(Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.control))
                    } else if let first = player.plan.segments.first?.exercise {
                        Text(first.how)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.Dusk.secondary)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: Theme.Spacing.lg) {
                HStack(spacing: 0) {
                    RoundControl(symbol: profile.vibration ? "iphone.radiowaves.left.and.right" : "iphone.slash",
                                 label: profile.vibration ? "Breath haptics on" : "Breath haptics off") {
                        profile.vibration.toggle()
                    }
                    .frame(maxWidth: .infinity)
                    Button {
                        player.start()
                    } label: {
                        Text("Start")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.Dusk.onLight)
                            .frame(width: Theme.Size.start, height: Theme.Size.start)
                            .background(.white, in: .circle)
                            .shadow(color: .white.opacity(0.35), radius: 28)
                            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    }
                    .buttonStyle(PressStyle())
                    RoundControl(symbol: "slider.horizontal.3", label: "Sound and feel") { showSounds = true }
                        .frame(maxWidth: .infinity)
                }
                lengthPicker
            }
            .padding(.bottom, Theme.Spacing.xl)
        }
    }

    @ViewBuilder private var lengthPicker: some View {
        if player.plan.isRoutine {
            Text(Formats.minutes(player.plan.minutes))
                .font(Theme.Typeface.callout.weight(.semibold))
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tap)
                .background(Theme.Dusk.card, in: .capsule)
        } else {
            Menu {
                Picker("Length", selection: $minutes) {
                    ForEach(Catalog.durations, id: \.self) { Text(Formats.minutes($0)).tag($0) }
                }
            } label: {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(Formats.minutes(player.plan.minutes))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.weight(.semibold))
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.Dusk.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tap)
                .background(Theme.Dusk.card, in: .capsule)
            }
            .accessibilityLabel("Length, \(Formats.minutes(player.plan.minutes))")
            .onChange(of: minutes) { _, new in player.setMinutes(new) }
        }
    }

    // MARK: Running

    private var running: some View {
        TimelineView(.animation(paused: player.state != .running)) { timeline in
            let frame = player.timeline.frame(at: player.elapsed(at: timeline.date))
            let segment = player.plan.segments[min(frame.segment, player.plan.segments.count - 1)]
            VStack(spacing: Theme.Spacing.lg) {
                topBar(showPattern: true, exercise: segment.exercise)
                if player.plan.isRoutine {
                    Text("\(frame.segment + 1) of \(player.plan.segments.count): \(segment.exercise.name)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.Dusk.secondary)
                        .contentTransition(.opacity)
                }
                BreathOrb(frame: frame)
                    .padding(.horizontal, Theme.Spacing.lg)
                VStack(spacing: Theme.Spacing.sm) {
                    Capsule()
                        .fill(Theme.Dusk.glass)
                        .frame(height: 3)
                        .overlay {
                            Capsule()
                                .fill(.white.opacity(0.85))
                                .scaleEffect(x: min(1, player.elapsed(at: timeline.date) / max(1, player.plan.seconds)),
                                             anchor: .leading)
                        }
                        .padding(.horizontal, Theme.Spacing.section)
                        .accessibilityHidden(true)
                    Text(Formats.clock(player.remaining(at: timeline.date)))
                        .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.Dusk.card, in: .capsule)
                        .accessibilityLabel("\(player.remaining(at: timeline.date)) seconds left")
                }
                controls
                    .padding(.bottom, Theme.Spacing.lg)
            }
        }
    }

    private var controls: some View {
        HStack(spacing: Theme.Spacing.xl) {
            RoundControl(symbol: profile.vibration ? "iphone.radiowaves.left.and.right" : "iphone.slash",
                         label: profile.vibration ? "Breath haptics on" : "Breath haptics off") {
                profile.vibration.toggle()
            }
            RoundControl(symbol: player.state == .running ? "pause.fill" : "play.fill",
                         label: player.state == .running ? "Pause" : "Resume", size: 76, filled: true) {
                if player.state == .running { player.pause() } else { player.resume() }
            }
            RoundControl(symbol: "stop.fill", label: "End session") { end() }
        }
        .sensoryFeedback(.selection, trigger: player.state)
    }

    private func topBar(showPattern: Bool, exercise: Exercise? = nil) -> some View {
        HStack {
            Button {
                end()
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .background(Theme.Dusk.card, in: .circle)
            }
            .accessibilityLabel("Close")
            Spacer()
            if showPattern, let exercise {
                PatternBadge(exercise: exercise)
            }
            Spacer()
            Button {
                showSounds = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.body.weight(.semibold))
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .background(Theme.Dusk.card, in: .circle)
            }
            .accessibilityLabel("Sound and feel")
            .opacity(showPattern ? 1 : 0)
            .disabled(!showPattern)
            .accessibilityHidden(!showPattern)
        }
        .foregroundStyle(Theme.Dusk.ink)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
    }

    // MARK: Ending

    /// Sessions under 30 seconds are not saved.
    private func end() {
        guard player.state == .running || player.state == .paused else {
            dismiss()
            return
        }
        let elapsed = player.elapsed()
        player.stop()
        if elapsed >= 30 {
            save(seconds: Int(elapsed))
        } else {
            dismiss()
        }
    }

    private func save(seconds: Int? = nil) {
        let length = seconds ?? Int(player.plan.seconds)
        let breaths = player.breaths()
        let start = player.startedAt ?? Date.now.addingTimeInterval(-Double(length))
        let session = BreathSession(date: start, sourceID: player.plan.sourceID, title: player.plan.title,
                                    seconds: length, breaths: breaths)
        context.insert(session)
        try? context.save()
        let all = sessions + (sessions.contains(session) ? [] : [session])
        let stats = Stats(sessions: all)
        summary = Summary(breaths: breaths, minutes: max(1, (length + 30) / 60), streak: stats.streak(), total: all.count)
        if profile.healthOn {
            Task { await MindfulMinutes.save(start: start, end: start.addingTimeInterval(Double(length))) }
        }
    }
}
