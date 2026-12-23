import SwiftData
import SwiftUI

/// The workout while it runs: 3-2-1, then the clock, steps, distance, pace and calories, with pause,
/// resume and end. Ending saves the workout and shows its summary.
struct LiveWorkoutView: View {
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var session: WorkoutSession
    @State private var confirmsEnd = false
    @State private var saved: WorkoutRecord?

    init(plan: WorkoutPlan, weightKg: Double, strideMeters: Double) {
        _session = State(initialValue: WorkoutSession(plan: plan, weightKg: weightKg, strideMeters: strideMeters))
    }

    var body: some View {
        NavigationStack {
            Group {
                if let saved {
                    WorkoutDetailView(workout: saved, isSummary: true)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") { dismiss() }
                            }
                        }
                } else {
                    switch session.phase {
                    case .countdown(let value):
                        countdown(value)
                    case .running, .paused, .finished:
                        live
                    }
                }
            }
            .background(Theme.background)
        }
        .task { await session.runCountdown() }
        .sensoryFeedback(.impact(weight: .medium), trigger: session.phase)
        .sensoryFeedback(.success, trigger: saved != nil)
        .interactiveDismissDisabled()
    }

    private func countdown(_ value: Int) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            Text("\(value)")
                .font(Theme.Typeface.countdown)
                .foregroundStyle(Theme.accent)
                .contentTransition(.numericText(countsDown: true))
                .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: value)
            Text("Get ready")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.secondary)
            Spacer()
            SecondaryButton(title: "Cancel") {
                session.cancel()
                dismiss()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var live: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = timeline.date
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Label(session.plan.kind.title, systemImage: session.plan.kind.symbol)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.secondary)
                        Text(Formats.clock(session.elapsed(at: now)))
                            .font(Theme.Typeface.clock)
                            .monospacedDigit()
                            .foregroundStyle(session.phase == .paused ? Theme.muted : Theme.ink)
                            .contentTransition(.numericText())
                        if session.phase == .paused {
                            Text("Paused")
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(Theme.accent)
                                .transition(Motion.popTransition(reduceMotion: reduceMotion))
                        }
                    }
                    if let progress = session.goalProgress(at: now, units: profile.units) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(progress >= 1 ? "Goal reached" : "Goal \(Int(progress * 100))%")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(progress >= 1 ? Theme.mint : Theme.secondary)
                            Meter(value: progress, tint: progress >= 1 ? Theme.mint : Theme.accent)
                        }
                        .sensoryFeedback(.success, trigger: progress >= 1) { old, new in !old && new }
                    }
                    Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                        GridRow {
                            LiveStat(title: "Steps", value: session.steps.formatted())
                            LiveStat(title: "Distance", value: Formats.distance(session.distance, units: profile.units, digits: 2),
                                     unit: profile.units.distanceSymbol)
                        }
                        GridRow {
                            LiveStat(title: "Pace", value: Formats.pace(secondsPerKm: session.paceSecondsPerKm(at: now), units: profile.units),
                                     unit: "/\(profile.units.distanceSymbol)")
                            LiveStat(title: "Calories", value: session.calories.formatted(), unit: "kcal")
                        }
                    }
                    if session.plan.kind.tracksRoute {
                        RouteMap(route: session.route, followsUser: true)
                            .frame(height: Theme.Size.liveMap)
                            .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        if session.locationDenied {
                            Label("Location is off, so no route is drawn. Steps still count.", systemImage: "location.slash")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
        }
        .safeAreaInset(edge: .bottom) { controls }
        .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: session.phase)
        .confirmationDialog("End workout?", isPresented: $confirmsEnd, titleVisibility: .visible) {
            Button("End and save") { end(save: true) }
            Button("Discard", role: .destructive) { end(save: false) }
        } message: {
            Text("Saving keeps it in your history.")
        }
    }

    private var controls: some View {
        HStack(spacing: Theme.Spacing.md) {
            if session.phase == .paused {
                roundButton("Resume", symbol: "play.fill", fill: Theme.accent, foreground: Theme.onAccent) { session.resume() }
                roundButton("End", symbol: "stop.fill", fill: Theme.raised, foreground: Theme.danger) { confirmsEnd = true }
            } else {
                roundButton("Pause", symbol: "pause.fill", fill: Theme.accent, foreground: Theme.onAccent) { session.pause() }
            }
        }
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Theme.background)
    }

    private func roundButton(_ title: String, symbol: String, fill: Color, foreground: Color,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .font(.title.weight(.bold))
                    .dynamicTypeSize(...Theme.TypeCap.glyph)
                    .foregroundStyle(foreground)
                    .frame(width: Theme.Size.liveControl, height: Theme.Size.liveControl)
                    .background(fill, in: .circle)
                Text(title)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
        }
        .buttonStyle(PressStyle())
        .transition(.opacity)
    }

    private func end(save: Bool) {
        guard save, let record = session.finish() else {
            session.cancel()
            dismiss()
            return
        }
        context.insert(record)
        try? context.save()
        saved = record
    }
}
