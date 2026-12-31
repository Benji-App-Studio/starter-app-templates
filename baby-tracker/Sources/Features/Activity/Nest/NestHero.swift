import SwiftData
import SwiftUI

/// The top of Activity: the nest of the last 24 hours, how things stand in large words, and the one
/// thing a tired parent does most.
struct NestHero: View {
    let profile: Profile
    /// The last days of this profile, newest first.
    let entries: [LogEntry]
    let nap: Reminder?
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// How far the new entry has come on its way into the nest.
    @State private var arrival = 0.0
    @State private var woven = 0
    @State private var showsKey = false

    var body: some View {
        TimelineView(.periodic(from: minuteMark, by: 60)) { timeline in
            let now = max(timeline.date, .now)
            let status = status(now: now)
            VStack(spacing: Theme.Spacing.lg) {
                Button { showsKey.toggle() } label: {
                    NestDial(entries: entries, now: now, isNight: isNight(now), arriving: model.fresh, arrival: model.fresh == nil ? 1 : arrival)
                        .background {
                            NestBowl(scene: status.scene)
                                .scaleEffect(NestDial.bowl + 0.03)
                        }
                        // Smaller on a small phone, so the button under it is on the first screen.
                        .containerRelativeFrame(.vertical) { height, _ in min(Theme.Size.nest, height * 0.36) }
                        // The sun and the moon go round outside the nest, over it at noon and under it at midnight.
                        .padding(.vertical, Theme.Spacing.md)
                        .contentShape(.circle)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("The last 24 hours")
                .accessibilityHint(showsKey ? "Hides what the pieces mean" : "Shows what the pieces mean")
                .padding(.top, Theme.Spacing.xs)
                .zIndex(1)
                if showsKey { NestKey().transition(Unfold()) }
                ZStack {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(status.title)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                            .accessibilityAddTraits(.isHeader)
                        Text(status.line)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .contentTransition(.numericText())
                    }
                    .multilineTextAlignment(.center)
                    // The minutes count up in place; another state brings its own words.
                    .id(status.scene)
                    .transition(WordSwap())
                }
                .frame(maxWidth: .infinity)
                if let action = status.action {
                    PrimaryButton(title: title(of: action)) { perform(action) }
                        .transition(WordSwap())
                }
            }
            .animation(Motion.step, value: status)
            .animation(Motion.card, value: showsKey)
        }
        .onChange(of: navigator.landings) { weave() }
        .sensoryFeedback(.impact(weight: .light), trigger: woven)
        .sensoryFeedback(.impact(weight: .medium), trigger: isAsleep)
    }

    /// Carries the new entry up to its hour and pushes it into the ring.
    private func weave() {
        arrival = 0
        withAnimation(reduceMotion ? nil : Motion.weave) {
            arrival = 1
        } completion: {
            model.fresh = nil
            arrival = 0
            woven += 1
        }
    }

    /// The words count whole minutes since the last change of sleep, so they turn over with it.
    private var minuteMark: Date {
        entries.first { $0.kind == .sleep }.map { $0.isRunning ? $0.start : $0.finish() } ?? model.today
    }

    private var isAsleep: Bool { entries.contains { $0.kind == .sleep && $0.isRunning } }

    private func status(now: Date) -> NestStatus {
        switch profile {
        case .baby(let baby):
            .baby(baby, sleeps: entries.filter { $0.kind == .sleep }, lastFeed: entries.first { $0.kind.isFeed }, nap: nap,
                  tracksSleep: model.isOn(.sleep), now: now)
        case .parent:
            .parent(name: model.parentName, today: entries.filter { $0.start >= model.today }, tracksMood: model.isOn(.mood))
        }
    }

    private func isNight(_ now: Date) -> Bool {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: now)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        return minutes < model.dayStartMinutes || minutes >= model.dayEndMinutes
    }

    private func title(of action: NestStatus.Action) -> String {
        switch action {
        case .fallAsleep: "\(name) fell asleep"
        case .wakeUp: "\(name) woke up"
        case .arrive: "My baby is here"
        case .checkIn: "How do you feel?"
        }
    }

    private var name: String {
        if case .baby(let baby) = profile { return baby.name }
        return ""
    }

    private func perform(_ action: NestStatus.Action) {
        switch action {
        case .fallAsleep:
            guard model.canLog else { return navigator.sheet = .plans }
            LogBook.fallAsleep(profile.id, context: context, model: model)
            navigator.quickSaves += 1
        case .wakeUp:
            // Always allowed: a timer must be able to stop, also after the trial.
            if let running = entries.first(where: { $0.kind == .sleep && $0.isRunning }) {
                LogBook.stop(running, context: context, model: model)
            }
        case .arrive:
            if case .baby(let baby) = profile { navigator.sheet = .arrival(baby) }
        case .checkIn:
            navigator.log(.mood, for: profile.id, model: model)
        }
    }
}
