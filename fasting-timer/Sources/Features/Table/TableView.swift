import SwiftData
import SwiftUI

/// The page with the candle: what time it is out, and what comes next. Hold to light it, blow to end the fast.
struct TableView: View {
    let book: FastBook
    let layout: TableLayout
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(FastLog.self) private var log
    @Environment(Candle.self) private var candle
    @Environment(Navigator.self) private var navigator
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Query private var waters: [DayLog]
    @State private var asksEarly = false
    @State private var ended = 0
    @State private var lit = 0

    private var active: Fast? { book.active }
    private var plan: FastingProtocol { preferences.plan }
    private var water: Int { waters.first { $0.day == clock.today }?.waterMilliliters ?? 0 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            CandleTouch(layout: layout, label: spokenCandle) { blow(byPip: false) }
                .allowsHitTesting(!navigator.isCutting)
            words
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, layout.safeTop + Theme.Spacing.sm)
            if !candle.isBusy, !navigator.isCutting {
                buttons
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, layout.barLift + Theme.Size.tabBar + 14)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .transition(Motion.foot(reduceMotion, height: layout.foot))
            }
        }
        .dynamicTypeSize(...Theme.Typeface.limit)
        .animation(Motion.arrive, value: candle.isBusy)
        .sensoryFeedback(.success, trigger: lit)
        .sensoryFeedback(.impact(weight: .medium), trigger: ended)
    }

    // MARK: Words

    @ViewBuilder private var words: some View {
        ZStack(alignment: .topLeading) {
            switch candle.moment {
            case _ where navigator.isCutting:
                // The words of `CutView` are here now.
                Color.clear.frame(height: 1)
            case .smoke(let time):
                SmokeWords(interval: time, isMoving: candle.isMoving)
            case .lighting, .blowing, .relighting:
                Color.clear.frame(height: 1)
            case .none:
                Group {
                    if let active { burningWords(active) } else { openWords }
                }
                .transition(Motion.words(reduceMotion))
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private func burningWords(_ fast: Fast) -> some View {
        let passed = fast.duration(at: clock.now)
        let left = fast.goalInterval - passed
        return VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Text(left > 0 ? (model.showsLeft ? "Left until \(FastFormat.time(fast.goalDate))" : "Out \(FastFormat.at(fast.goalDate, now: clock.now))")
                     : "Your candle burned down")
                    .font(Theme.Typeface.heading)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit, alignment: .leading)
                lengthButton(fast.goalHours)
            }
            Button { withAnimation(Motion.quick) { model.showsLeft.toggle() } } label: {
                BigTime(interval: model.showsLeft && left > 0 ? left : passed)
                    .animation(Motion.amount, value: FastFormat.parts(passed).minutes)
                    .contentShape(.rect)
            }
            .buttonStyle(SinkStyle())
            .disabled(left <= 0)
            .accessibilityHint(left > 0 ? (model.showsLeft ? "Shows how long it burns" : "Shows what is left") : "")
            HStack(spacing: 0) {
                Text(left > 0 ? "Since \(FastFormat.moment(fast.startedAt, now: clock.now))" : "\(FastFormat.duration(-left)) past your \(fast.goalHours) hours")
                    .font(Theme.Typeface.note)
                    .foregroundStyle(Theme.onScene)
                QuietButton(title: "Change", color: Theme.sceneLink) { navigator.sheet = .edit(fast, day: clock.today) }
                    .font(Theme.Typeface.note)
                    .accessibilityLabel("Change when it was lit")
            }
            careButton
        }
        .foregroundStyle(Theme.ink)
    }

    private var openWords: some View {
        let start = preferences.nextStart(after: clock.now)
        let isLate = start <= clock.now
        return VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Text(isLate ? "Last bite?" : "The kitchen is open")
                    .font(Theme.Typeface.heading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit, alignment: .leading)
                lengthButton(plan.fastHours)
            }
            Text(isLate ? "Light your candle" : "Until \(FastFormat.time(start))")
                .font(Theme.Typeface.display)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 0) {
                Text("Lit now, it is out \(FastFormat.at(clock.now.addingTimeInterval(Double(plan.fastHours) * 3600), now: clock.now)).")
                    .font(Theme.Typeface.note)
                    .foregroundStyle(Theme.onScene)
            }
            QuietButton(title: "I ate my last bite earlier", color: Theme.sceneLink) { navigator.sheet = .lateStart }
                .padding(.leading, -Theme.Spacing.md)
            careButton
        }
        .foregroundStyle(Theme.ink)
    }

    @ViewBuilder private var careButton: some View {
        if model.profile.needsCare {
            QuietButton(title: CareConfig.title, color: Theme.sceneLink) { navigator.sheet = .care }.padding(.leading, -Theme.Spacing.md)
        }
    }

    /// The length of the candle. A tap takes the knife.
    private func lengthButton(_ hours: Int) -> some View {
        Button { navigator.cut(true) } label: {
            HStack(spacing: 7) {
                Text("\(hours) h").font(Theme.Typeface.heading)
                Image(systemName: "scissors").font(.footnote.weight(.bold))
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.hit)
            .background(Theme.card, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel("\(hours) hours")
        .accessibilityHint("Changes the length of the candle")
    }

    // MARK: Buttons

    private var buttons: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if active == nil {
                HoldButton(needsHold: !reduceMotion && !voiceOver, onNear: candle.bringMatch) { light(at: .now) }
            } else {
                MainButton(title: "Blow it out") { blow(byPip: true) }
                    .confirmationDialog("Blow it out now?", isPresented: $asksEarly, titleVisibility: .visible) {
                        Button("Blow it out") { finish(byPip: true) }
                        Button("Let it burn", role: .cancel) {}
                    } message: {
                        if let active { Text("\(FastFormat.duration(active.goalDate.timeIntervalSince(clock.now))) of wax is left. It counts as the time it burned.") }
                    }
            }
            WaterGlass(milliliters: water, goal: model.profile.waterGoalMl, metric: model.profile.usesMetric,
                       onDrink: { WaterLog.add(WaterLog.glass, on: clock.today, context: context) },
                       onTakeBack: { WaterLog.add(-WaterLog.glass, on: clock.today, context: context) },
                       onOpen: { navigator.sheet = .water })
        }
    }

    private func light(at start: Date) {
        guard active == nil, !candle.isBusy else { return }
        guard log.light(plan, at: start, context: context) != nil else { return }
        candle.light(startedAt: start)
        preferences.hasStartedFast = true
        lit += 1
    }

    /// Before the goal it asks first. A finger that pushes the flame asks too.
    private func blow(byPip: Bool) {
        guard let active, !candle.isBusy else { return }
        if active.isGoalReached(at: .now) { finish(byPip: byPip) } else { asksEarly = true }
    }

    private func finish(byPip: Bool) {
        // Saved first: when that fails the candle burns on.
        guard let active, log.blowOut(active, context: context) else { return }
        candle.blowOut(after: active.duration(at: .now), byPip: byPip, nextHours: plan.fastHours)
        ended += 1
        Task {
            // The day comes first, then the page asks how it was.
            while candle.isBusy { try? await Task.sleep(for: .milliseconds(120)) }
            try? await Task.sleep(for: .milliseconds(500))
            if navigator.sheet == nil, navigator.tab == .table, active.endedAt != nil { navigator.sheet = .done(active) }
        }
    }

    private var spokenCandle: String {
        guard let active else { return "A new candle of \(plan.fastHours) hours" }
        let left = active.goalDate.timeIntervalSince(clock.now)
        return left > 0 ? "The candle burns. \(FastFormat.spoken(left)) of \(active.goalHours) hours is left."
            : "The candle burned down. It was \(active.goalHours) hours long."
    }
}
