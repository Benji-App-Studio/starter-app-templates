import SwiftUI

/// The centre tab, always on the night sky: the clock, the timer, when you would wake at your
/// goal, a row of mixes and one Start or Stop button.
struct SleepView: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsTimer = false

    var body: some View {
        ZStack {
            NightBackdrop()
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    TimelineView(.everyMinute) { context in
                        VStack(spacing: Theme.Spacing.xs) {
                            Text(context.date, format: .dateTime.hour().minute())
                                .font(Theme.Typeface.clock)
                                .foregroundStyle(Theme.onSky)
                                .monospacedDigit()
                                .minimumScaleFactor(0.5)
                                .lineLimit(1)
                                .contentTransition(.numericText())
                                .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: context.date)
                            Text("Sleep \(NightFormat.goal(model.goalMinutes)) and wake around \(wake(from: context.date))")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.onSkySecondary)
                                .multilineTextAlignment(.center)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    Button { showsTimer = true } label: {
                        Label(timerLabel, systemImage: "timer")
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .foregroundStyle(Theme.onSky)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .background(Theme.skyCard, in: .capsule)
                            .overlay { Capsule().strokeBorder(Theme.skyStroke, lineWidth: Theme.Stroke.hairline) }
                            .contentTransition(.numericText(countsDown: true))
                            .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: mixer.remainingSeconds)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityHint("Sets the sleep timer")

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Mixes for tonight")
                            .font(Theme.Typeface.cardTitle)
                            .foregroundStyle(Theme.onSky)
                            .accessibilityAddTraits(.isHeader)
                        ScrollView(.horizontal) {
                            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                                ForEach(MixLibrary.all) { mix in
                                    Button {
                                        Playback.start(mix, model: model, mixer: mixer)
                                    } label: {
                                        MixCover(mix: mix, size: 132, isLocked: !(model.entitled || mix.isFree), isCurrent: mixer.title == mix.title && mixer.hasSounds)
                                            .environment(\.colorScheme, .dark)
                                    }
                                    .buttonStyle(PressStyle())
                                }
                            }
                        }
                        .scrollIndicators(.hidden)
                        .scrollClipDisabled()
                    }

                    Text(status)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.onSkySecondary)
                        .multilineTextAlignment(.center)
                        .contentTransition(.opacity)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.hero)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button(action: startOrStop) {
                    Text(mixer.isPlaying ? "Stop" : "Start")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.skyTop)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                        .background(Theme.onSky, in: .capsule)
                }
                .buttonStyle(PressStyle())
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.sm)
                .sensoryFeedback(.impact(weight: .medium), trigger: mixer.isPlaying)
            }
        }
        .environment(\.colorScheme, .dark)
        .sheet(isPresented: $showsTimer) {
            DurationSheet(target: .tonight, initialMinutes: mixer.timerMinutes)
        }
    }

    private var timerLabel: String {
        if let remaining = mixer.remainingSeconds { return "Fades out in \(NightFormat.countdown(remaining))" }
        return mixer.timerMinutes.map { "Timer · \(NightFormat.timer($0))" } ?? "No timer · plays all night"
    }

    private var status: String {
        if mixer.isPlaying { return "Playing \(mixer.title): \(SoundLibrary.list(mixer.sounds))" }
        if let note = mixer.note { return note.message }
        return mixer.hasSounds ? "\(mixer.title) is ready. Press Start." : "Pick a mix, then press Start."
    }

    private func wake(from now: Date) -> String {
        now.addingTimeInterval(Double(model.goalMinutes) * 60).formatted(date: .omitted, time: .shortened)
    }

    private func startOrStop() {
        if mixer.isPlaying {
            mixer.pause()
        } else if mixer.hasSounds {
            mixer.play()
        } else if let first = MixLibrary.all.first(where: \.isFree) {
            Playback.start(first, model: model, mixer: mixer)
        }
    }
}
