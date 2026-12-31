import SwiftUI

/// Everything before the app, in one room. Noa is always there; only the paper in front of her changes:
/// the questions, a first real stretch, your plan, the plans you can buy, and the start.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.now) private var now
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var player: ClassPlayer?
    @State private var hasStretched = false
    /// The pose of the last activity you tapped, where you can choose more than one.
    @State private var tappedArt: String?
    /// The light of the time you choose for your reminder.
    @State private var chosenHour: RoomHour?
    @State private var isLeaving = false
    /// The pose on the screen. When the paper moves, Noa waits for it before she changes.
    @State private var shownArt: String?

    /// Room for the buttons on the wall, above Noa.
    private static let artTop = Theme.Size.tapTarget + Theme.Spacing.sm
    private static let firstPose = Catalog.pose("neck-stretch")

    private var hour: RoomHour { chosenHour ?? RoomHour(at: now) }

    private var scene: IntroScene {
        switch model.stage {
        case .paywall: return .paywall
        case .setup, .app: return .start
        case .questions: break
        }
        switch model.step {
        case .welcome: return .welcome
        case .plan: return .plan
        case .firstStretch: return hasStretched ? .stretched : player == nil ? .offer : .stretching
        default: return .question(model.step)
        }
    }

    private var isStretching: Bool { scene == .stretching }

    private var isQuestion: Bool {
        if case .question = scene { return true }
        return false
    }

    var body: some View {
        GeometryReader { screen in
            let full = screen.size.height + screen.safeAreaInsets.top + screen.safeAreaInsets.bottom
            let leastArt: CGFloat = typeSize.isAccessibilitySize || full < 700 ? 100 : 150
            VStack(spacing: 0) {
                NoaOnMat(art: shownArt ?? art, isPlaying: player?.isPaused != true)
                    .frame(minHeight: leastArt, maxHeight: .infinity)
                    .anchorPreference(key: StageAnchor.self, value: .bounds) { $0 }
                    .offset(x: isLeaving && !reduceMotion ? -screen.size.width * 1.2 : 0)
                    .opacity(isLeaving && reduceMotion ? 0 : 1)
                    .padding(.top, Self.artTop)
                ZStack(alignment: .bottom) {
                    if let player, isStretching {
                        FirstStretchScreen(player: player)
                            .transition(.asymmetric(insertion: .identity, removal: .opacity.animation(Motion.wordsOut)))
                    } else {
                        paper(full: full, bottom: screen.safeAreaInsets.bottom,
                              most: screen.size.height - leastArt - Self.artTop - Theme.Spacing.sm)
                            .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                    }
                }
                .offset(y: isLeaving && !reduceMotion ? full : 0)
                .opacity(isLeaving && reduceMotion ? 0 : 1)
                .layoutPriority(1)
            }
            .overlay(alignment: .top) {
                header
                    .offset(y: isLeaving ? -160 : 0)
            }
            .backgroundPreferenceValue(StageAnchor.self) { anchor in
                GeometryReader { room in
                    let horizon = isLeaving
                        ? Room.pageHorizon(width: screen.size.width, height: full, top: screen.safeAreaInsets.top,
                                           stage: typeSize.isAccessibilitySize ? Room.smallStage : 0.34)
                        : anchor.map { room[$0].maxY - PlayerStage.horizon(in: room[$0].size) }
                    ClassRoom(hour: hour, dusk: isStretching ? 1 : 0, horizonAt: horizon)
                }
                .ignoresSafeArea()
            }
            .animation(reduceMotion ? Motion.step : Motion.arrive, value: scene)
        }
        .toolbarColorScheme(hour.isDim ? .dark : .light, for: .navigationBar)
        .task(id: art) {
            if shownArt != nil, !isQuestion, !reduceMotion { try? await Task.sleep(for: .milliseconds(560)) }
            guard !Task.isCancelled else { return }
            shownArt = art
        }
        .onChange(of: player?.isFinished) { _, isFinished in
            if isFinished == true { hasStretched = true }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { player?.pause() }
        }
        .onDisappear(perform: stopStretch)
        .sensoryFeedback(.selection, trigger: art)
        .sensoryFeedback(.success, trigger: hasStretched) { _, new in new }
    }

    // MARK: The paper

    /// `most` is the height that is left when Noa is at her smallest.
    private func paper(full: CGFloat, bottom: CGFloat, most: CGFloat) -> some View {
        ZStack(alignment: .top) {
            panel(full: full, most: most)
                .id(scene)
                .transition(.asymmetric(insertion: .identity, removal: .opacity.animation(Motion.wordsOut)))
        }
        .frame(maxWidth: .infinity)
        // A phone with a Home button has no safe area there.
        .padding(.bottom, bottom > 0 ? 0 : Theme.Spacing.sm)
        .clipShape(.rect(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
        .paper()
    }

    @ViewBuilder private func panel(full: CGFloat, most: CGFloat) -> some View {
        switch scene {
        case .welcome:
            WelcomePanel { model.step = .goal }
        case .question(let step):
            QuestionPanel(step: step, onArt: { tappedArt = $0 }, onNext: next)
                // The same height for every question, so the room stands still.
                .frame(height: min(most, typeSize.isAccessibilitySize ? full * 0.66 : min(490, full * 0.62)))
        case .offer, .stretching:
            FirstStretchPanel(isDone: false, onMain: stretch, onSkip: next)
        case .stretched:
            FirstStretchPanel(isDone: true, onMain: next, onSkip: nil)
        case .plan:
            PlanPanel { model.questionsDone = true }
        case .paywall:
            PaywallPanel(topic: paywallTopic)
                .frame(height: min(most, full * (typeSize.isAccessibilitySize ? 0.78 : full < 750 ? 0.72 : 0.68)))
        case .start:
            StartPanel(chosenHour: $chosenHour, onDone: leave)
        }
    }

    /// Your program, or everything when your program is free.
    private var paywallTopic: PaywallTopic {
        guard let program = model.recommendedProgram, !program.isFree else { return .everything }
        return .yourProgram(program)
    }

    // MARK: On the wall

    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if canGoBack {
                RoomButton(symbol: "chevron.left", label: "Back", hour: hour, action: back)
                    .transition(.offset(x: -80))
            }
            if case .question(let step) = scene {
                StripeBar(stripes: OnboardingStep.questions.indices.map { index in
                    let threads = ClassCategory.allCases
                    return MatStripe(color: threads[index % threads.count].thread, weight: 1)
                }, value: Double(step.questionsBefore) / Double(OnboardingStep.questions.count),
                          track: hour.isDim ? .black.opacity(0.22) : .white.opacity(0.55), label: "Questions", animation: Motion.unroll)
                    .transition(.offset(y: -120))
            } else {
                Spacer(minLength: 0)
            }
            switch scene {
            case .offer, .stretching:
                RoomButton(symbol: model.voiceLevel == .off ? "speaker.slash.fill" : "speaker.wave.2.fill",
                           label: model.voiceLevel == .off ? "Turn Noa's voice on" : "Turn Noa's voice off",
                           hour: isStretching ? .night : hour, action: toggleVoice)
                    .transition(.offset(x: 80))
            case .paywall:
                RoomButton(symbol: "xmark", label: "Close and continue free", hour: hour) { model.paywallSeen = true }
                    .transition(.offset(x: 80))
            default:
                EmptyView()
            }
        }
        .frame(minHeight: Theme.Size.tapTarget)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
    }

    private var canGoBack: Bool {
        switch scene {
        case .question, .offer, .stretched, .plan: true
        case .welcome, .stretching, .paywall, .start: false
        }
    }

    // MARK: Noa

    private var art: String {
        switch scene {
        case .welcome: "noa-wave"
        case .question(let step): art(for: step)
        case .offer, .stretching: Self.firstPose?.art ?? "noa-neck-stretch"
        case .stretched: "noa-cheer"
        case .plan, .paywall: model.recommendedProgram?.art ?? "noa-side-bend"
        case .start: model.startProgram.art
        }
    }

    /// The pose of your answer. Before there is one, she stays in the pose of the answer before.
    private func art(for step: OnboardingStep) -> String {
        if step.takesMany, let tappedArt { return tappedArt }
        let chosen = model.chosen(for: step)
        if let option = model.options(for: step).first(where: { chosen.contains($0.id) }) { return option.art }
        guard let previous = step.previous, previous.question != nil else { return "noa-wave" }
        return art(for: previous)
    }

    // MARK: Steps

    private func next() {
        stopStretch()
        if let next = model.step.next { model.step = next }
    }

    private func back() {
        stopStretch()
        hasStretched = false
        if let previous = model.step.previous { model.step = previous }
    }

    private func toggleVoice() {
        model.voiceLevel = model.voiceLevel == .off ? .full : .off
        player?.coach.set(level: model.voiceLevel, volume: model.voiceVolume)
    }

    private func stretch() {
        guard let pose = Self.firstPose,
              let item = Catalog.classes.first(where: { $0.poses.contains(pose) }) else { return next() }
        let player = ClassPlayer(launch: ClassLaunch(stretchClass: item), parts: model.firstStretchParts(pose),
                                 coach: Coach(level: model.voiceLevel, volume: model.voiceVolume),
                                 opening: .tryOne, closing: .firstDone)
        self.player = player
        player.start()
    }

    private func stopStretch() {
        player?.stop()
        player = nil
    }

    /// The paper and Noa leave, the room stays, and Home comes in over it.
    private func leave() {
        let changesLight = hour != RoomHour(at: .now)
        chosenHour = nil
        Task {
            if changesLight { try? await Task.sleep(for: .seconds(1.1)) }
            withAnimation(Motion.leave) { isLeaving = true }
            try? await Task.sleep(for: Motion.leaving)
            withTransaction(\.disablesAnimations, true) { model.setupDone = true }
        }
    }
}
