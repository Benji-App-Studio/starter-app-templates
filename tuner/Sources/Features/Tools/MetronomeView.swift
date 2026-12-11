import SwiftUI

/// The metronome: time signature and subdivision, the tempo with its Italian name, a light per
/// beat, the big play button inside a ring that fills through the bar, tap tempo and volume.
struct MetronomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var engine = MetronomeEngine()
    @State private var taps = 0

    private let subdivisionNames = [1: "Quarter", 2: "Eighths", 3: "Triplets", 4: "Sixteenths"]

    var body: some View {
        @Bindable var engine = engine
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                HStack(spacing: Theme.Spacing.sm) {
                    menuTile(label: "T.S.", value: "\(engine.settings.beatsPerBar)/4") {
                        Picker("Time signature", selection: $engine.settings.beatsPerBar) {
                            ForEach(MetronomeEngine.timeSignatures, id: \.self) { Text("\($0)/4").tag($0) }
                        }
                    }
                    .accessibilityIdentifier("metronome-signature")
                    menuTile(label: "Sub div.", value: subdivisionNames[engine.settings.subdivision] ?? "") {
                        Picker("Subdivision", selection: $engine.settings.subdivision) {
                            ForEach(MetronomeEngine.subdivisions, id: \.self) { Text(subdivisionNames[$0] ?? "").tag($0) }
                        }
                    }
                    .accessibilityIdentifier("metronome-subdivision")
                }
                tempo
                beatLights
                playButton
                HStack(spacing: Theme.Spacing.md) {
                    Button {
                        engine.tap()
                        taps += 1
                    } label: {
                        Text("TAP")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.playButton * 0.7, height: Theme.Size.tapTarget + Theme.Spacing.xs)
                            .background(Theme.well, in: .capsule)
                            .overlay(Capsule().stroke(Theme.hairline, lineWidth: Theme.Stroke.hairline))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Tap tempo")
                    .accessibilityIdentifier("metronome-tap")
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "speaker.fill")
                            .foregroundStyle(Theme.muted)
                        Slider(value: $engine.settings.volume, in: 0...1)
                            .tint(Theme.accent)
                            .accessibilityLabel("Volume")
                        Image(systemName: "speaker.wave.3.fill")
                            .foregroundStyle(Theme.muted)
                    }
                }
                Toggle(isOn: $engine.settings.accentsDownbeat) {
                    Label("Accent the first beat", systemImage: "music.note")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                }
                .tint(Theme.accent)
                .card(padding: Theme.Spacing.md)
                if let error = engine.startError {
                    Text(error)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.danger)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationTitle("Metronome")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.impact(weight: .light), trigger: engine.beatCount) { _, _ in model.hapticsOn && engine.isRunning }
        .sensoryFeedback(.selection, trigger: taps)
        .sensoryFeedback(.selection, trigger: engine.settings.beatsPerBar)
        .sensoryFeedback(.selection, trigger: engine.settings.subdivision)
        .onDisappear { engine.stop() }
    }

    private func menuTile<Content: View>(label: String, value: String, @ViewBuilder content: () -> Content) -> some View {
        Menu {
            content()
        } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Overline(text: label)
                Text(value)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.lg)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        }
    }

    private var tempo: some View {
        @Bindable var engine = engine
        return VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.lg) {
                stepButton(symbol: "minus", label: "Slower") { engine.nudge(by: -1) }
                VStack(spacing: 0) {
                    Text("\(Int(engine.settings.bpm))")
                        .font(Theme.Typeface.bigNumber.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText(value: engine.settings.bpm))
                        .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: engine.settings.bpm)
                    Text("BPM · \(engine.tempoName)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                }
                .frame(minWidth: Theme.Size.playButton * 1.2)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("metronome-bpm")
                stepButton(symbol: "plus", label: "Faster") { engine.nudge(by: 1) }
            }
            Slider(value: $engine.settings.bpm, in: MetronomeEngine.bpmRange, step: 1)
                .tint(Theme.accent)
                .accessibilityLabel("Tempo")
                .accessibilityValue("\(Int(engine.settings.bpm)) beats per minute")
        }
    }

    private func stepButton(symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(Theme.Typeface.title3.weight(.bold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget + Theme.Spacing.xs, height: Theme.Size.tapTarget + Theme.Spacing.xs)
                .background(Theme.well, in: .circle)
        }
        .buttonStyle(PressStyle())
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(label)
    }

    private var beatLights: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(0..<engine.settings.beatsPerBar, id: \.self) { beat in
                let isOn = engine.isRunning && engine.beatInBar == beat
                Circle()
                    .fill(isOn ? (beat == 0 ? Theme.magenta : Theme.accent) : Theme.track)
                    .frame(width: Theme.Spacing.md, height: Theme.Spacing.md)
                    .scaleEffect(isOn && !reduceMotion ? 1.35 : 1)
                    .neonGlow(beat == 0 ? Theme.magenta : Theme.accent, isOn: isOn)
            }
        }
        .animation(Motion.beat, value: engine.beatCount)
        .accessibilityHidden(true)
    }

    private var playButton: some View {
        let fraction = engine.isRunning ? Double(engine.beatInBar + 1) / Double(max(1, engine.settings.beatsPerBar)) : 0
        return Button { engine.toggle() } label: {
            ZStack {
                Circle()
                    .stroke(Theme.track, lineWidth: Theme.Stroke.ring)
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .neonGlow(Theme.accent, isOn: engine.isRunning)
                    .animation(Motion.animation(Motion.beat, reduceMotion: reduceMotion), value: fraction)
                Circle()
                    .fill(engine.isRunning ? Theme.accent : Theme.surface)
                    .padding(Theme.Stroke.ring + Theme.Spacing.sm)
                Image(systemName: engine.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: Theme.Size.playButton * 0.35, weight: .bold))
                    .foregroundStyle(engine.isRunning ? Theme.onAccent : Theme.ink)
                    .contentTransition(.symbolEffect(.replace))
            }
            .frame(width: Theme.Size.metronomeRing * 0.85, height: Theme.Size.metronomeRing * 0.85)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(engine.isRunning ? "Stop metronome" : "Start metronome")
        .accessibilityIdentifier("metronome-play")
        .sensoryFeedback(.impact(weight: .medium), trigger: engine.isRunning)
    }
}
