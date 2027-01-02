import SwiftData
import SwiftUI

/// Posy shows each pose; the ring round it is the time.
struct RoutinePlayer: View {
    let routine: Routine
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var clock: RoutineClock

    init(routine: Routine) {
        self.routine = routine
        _clock = State(initialValue: RoutineClock(routine.steps))
    }

    /// With very large text the words need the room.
    private var isLarge: Bool { textSize.isAccessibilitySize }
    private var place: Int { switch clock.stage { case .ready: -1; case .pose(let index): index; case .done: routine.steps.count } }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                CloseButton { dismiss() }
                HStack(spacing: 6) {
                    ForEach(routine.steps.indices, id: \.self) { index in
                        LittlePetal(size: 18).fill(index < place || clock.stage == .done ? Theme.rose : index == place ? Theme.rose.opacity(0.55) : Theme.ink.opacity(0.16)).frame(width: 18, height: 22)
                    }
                }
                .frame(maxWidth: .infinity)
                .animation(Motion.quick, value: place)
                .accessibilityElement().accessibilityLabel(place < 0 ? "Not started" : "Pose \(min(place + 1, routine.steps.count)) of \(routine.steps.count)")
                Color.clear.frame(width: Theme.Size.hit, height: Theme.Size.hit)
            }
            .padding(.top, Theme.Spacing.xs)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    picture
                    ZStack { words.id(place).transition(change) }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(.center, for: .alignment)
            .scrollIndicators(.hidden)
            .mask { VStack(spacing: 0) { Color.black; LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 20) } }
            foot.padding(.bottom, Theme.Spacing.sm)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .background { LinearGradient(colors: [model.homeTheme.top, model.homeTheme.bottom], startPoint: .top, endPoint: .bottom).ignoresSafeArea() }
        .animation(Motion.slide, value: place)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .sensoryFeedback(.impact(weight: .medium), trigger: place)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(200))
                clock.look()
            }
        }
        .onChange(of: scenePhase) { if scenePhase != .active { clock.rest() } }
        .onChange(of: clock.isRunning) { UIApplication.shared.isIdleTimerDisabled = clock.isRunning }
        .onChange(of: clock.stage) { if clock.stage == .done, clock.counts { save() } }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var change: AnyTransition {
        reduceMotion ? .opacity : .asymmetric(insertion: .offset(x: 60).combined(with: .opacity).animation(Motion.arrive.delay(0.1)), removal: .offset(x: -60).combined(with: .opacity).animation(.easeIn(duration: 0.18)))
    }

    private var show: Routine.Step.Show { clock.index.map { routine.steps[$0].show } ?? .posy(clock.stage == .done ? .welcome : routine.cover) }

    private var picture: some View {
        ZStack {
            Circle().fill(Theme.card.opacity(0.62))
            switch show {
            case .posy(let pose): PosyView(pose: pose, isPlaying: clock.isRunning || clock.index == nil).padding(isLarge ? 21 : 42).offset(y: isLarge ? -14 : -28).transition(change).id(pose)
            case .breath: BreathFlower(clock: clock).padding(isLarge ? 15 : 30).transition(change)
            }
            if let index = clock.index {
                TimelineView(.animation(minimumInterval: 1 / 30, paused: !clock.isRunning)) { time in
                    Circle().trim(from: 0, to: min(1, clock.elapsed(time.date) / Double(routine.steps[index].seconds)))
                        .stroke(Theme.rose, style: StrokeStyle(lineWidth: 6, lineCap: .round)).rotationEffect(.degrees(-90)).padding(3)
                }
                .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: isLarge ? 165 : 330)
        .aspectRatio(1, contentMode: .fit)
        .clipShape(.circle)
    }

    @ViewBuilder private var words: some View {
        VStack(spacing: Theme.Spacing.xs) {
            switch clock.stage {
            case .ready:
                title(routine.title)
                text("\(routine.text) \(routine.note)")
            case .pose(let index):
                title(routine.steps[index].name)
                TimelineView(.periodic(from: .now, by: 0.5)) { time in
                    let left = max(0, Double(routine.steps[index].seconds) - clock.elapsed(time.date))
                    Text(Duration.seconds(left.rounded(.up)).formatted(.time(pattern: .minuteSecond))).font(Theme.Typeface.number).monospacedDigit().foregroundStyle(Theme.ink)
                }
                text(routine.steps[index].cue)
            case .done:
                title(clock.counts ? "Well done" : "That was the last one")
                text(clock.counts ? "It is written on today's petal." : "Come back when you have a few minutes.")
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private func title(_ words: String) -> some View { Text(words).font(Theme.Typeface.number).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader) }
    private func text(_ words: String) -> some View { Text(words).font(Theme.Typeface.body).foregroundStyle(Theme.ink.opacity(0.86)).fixedSize(horizontal: false, vertical: true) }

    @ViewBuilder private var foot: some View {
        switch clock.stage {
        case .ready: MainButton(title: "Start", symbol: "play.fill") { clock.start() }
        case .pose(let index):
            HStack(spacing: Theme.Spacing.xs) {
                RoundButton(symbol: "backward.fill", name: "Pose before") { clock.go(to: max(0, index - 1)) }
                MainButton(title: clock.isRunning ? "Pause" : "Go on", symbol: clock.isRunning ? "pause.fill" : "play.fill") { clock.toggle() }
                RoundButton(symbol: "forward.fill", name: "Next pose") { clock.go(to: index + 1) }
            }
        case .done: MainButton(title: "Done") { dismiss() }
        }
    }

    private func save() {
        DayLogs.change(Day(at: .now), in: context) { if !$0.workouts.contains(routine.id) { $0.workouts.append(routine.id) } }
    }
}

/// Four seconds in, four still, four out, four still. The flower opens and closes with it.
private struct BreathFlower: View {
    let clock: RoutineClock
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: !clock.isRunning)) { time in
            let place = clock.elapsed(time.date).truncatingRemainder(dividingBy: 16), t = place.truncatingRemainder(dividingBy: 4) / 4
            let air = place < 4 ? ease(t) : place < 8 ? 1 : place < 12 ? 1 - ease(t) : 0
            ZStack {
                FlowerDrawing(petals: Self.petals, palette: .living(accent: scheme == .dark ? AppConfig.accentDark : AppConfig.accentLight, isDark: scheme == .dark), open: 0, breath: air)
                    .scaleEffect(0.62 + 0.38 * air)
                Text(place < 4 ? "In" : place < 8 ? "Hold" : place < 12 ? "Out" : "Rest")
                    .font(Theme.Typeface.heading).foregroundStyle(.white).shadow(color: .black.opacity(0.4), radius: 4)
                    .dynamicTypeSize(...DynamicTypeSize.large)
            }
        }
    }

    private static let petals = Array(repeating: Petal(), count: 16)
    private func ease(_ t: Double) -> Double { t * t * (3 - 2 * t) }
}
