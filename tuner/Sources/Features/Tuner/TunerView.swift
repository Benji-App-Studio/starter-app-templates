import SwiftUI

/// The Tuner tab: instrument and tuning, AUTO, the needle dial and the headstock with a button per
/// string. Listens only while the tab is on screen.
struct TunerView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var engine = TunerEngine()
    @State private var showsPicker = false
    #if DEBUG
    /// Debug builds: tapping a string plucks a synthetic note that glides into tune, so the dial can
    /// be checked in the Simulator where there is no instrument.
    @State private var testTone = false
    #endif

    private var activeNote: Int? {
        guard let index = engine.activeString, model.tuning.notes.indices.contains(index) else { return nil }
        return model.tuning.notes[index]
    }

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    header
                    if !model.tunerIntroSeen, !engine.hasSignal {
                        introCard
                            .transition(.opacity)
                    }
                    statusNotice
                    TunerDial(cents: engine.cents, hasSignal: engine.hasSignal, isInTune: engine.isInTune,
                              noteName: activeNote.map(PitchMath.name(midi:)), octave: activeNote.map(PitchMath.octave(midi:)))
                    if engine.allTuned {
                        allTunedBanner
                            .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }
                    HeadstockView(instrument: model.instrument, tuning: model.tuning, activeString: engine.activeString,
                                  tunedStrings: engine.tunedStrings, leftHanded: model.leftHanded, onTap: tapString)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
                .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: engine.allTuned)
                .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: model.tunerIntroSeen)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showsPicker) {
                InstrumentPickerSheet()
                    .presentationDetents([.medium, .large])
            }
        }
        .sensoryFeedback(.success, trigger: engine.inTuneEvents) { _, _ in model.hapticsOn }
        .sensoryFeedback(.impact(weight: .heavy), trigger: engine.allTunedEvents) { _, _ in model.hapticsOn }
        .onAppear(perform: configure)
        .onChange(of: model.tuning) { configure() }
        .onChange(of: model.instrumentID) { configure() }
        .onChange(of: model.autoMode) { configure() }
        .onChange(of: model.referencePitch) { configure() }
        .onChange(of: engine.hasSignal) { _, heard in
            if heard { model.tunerIntroSeen = true }
        }
        .task(id: listenKey) { await listen() }
    }

    // MARK: Pieces

    private var header: some View {
        @Bindable var model = model
        // At accessibility text sizes AUTO drops under the title so the instrument name can wrap.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Theme.Spacing.sm))
        return layout {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(AppConfig.name)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Button { showsPicker = true } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: Theme.Spacing.xxs) {
                            Text(model.instrument.name)
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Image(systemName: "chevron.right")
                                .font(Theme.Typeface.small.weight(.bold))
                                .foregroundStyle(Theme.muted)
                        }
                        Text(model.tuning.name)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.accent)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(minHeight: Theme.Size.tapTarget, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("tuner-picker")
                .accessibilityHint("Changes the instrument and tuning")
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
            #if DEBUG
            testToneButton
            #endif
            // A real switch, like the reference: AUTO picks the string from the pitch heard.
            Toggle(isOn: $model.autoMode) {
                Text("AUTO")
                    .font(Theme.Typeface.overline)
                    .foregroundStyle(model.autoMode ? Theme.accent : Theme.muted)
            }
            .fixedSize()
            .tint(Theme.accent)
            .accessibilityLabel("Auto string detection")
            .accessibilityIdentifier("tuner-auto")
            .sensoryFeedback(.selection, trigger: model.autoMode)
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private var introCard: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "waveform")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.accent)
                .symbolEffect(.variableColor.iterative, isActive: !reduceMotion)
            Text("Start tuning by playing a string")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: Theme.Spacing.xs)
            Button("Tune later") { model.tunerIntroSeen = true }
                .font(Theme.Typeface.caption.weight(.bold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.well, in: .capsule)
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("tuner-later")
        }
        .card(padding: Theme.Spacing.sm)
    }

    @ViewBuilder
    private var statusNotice: some View {
        switch engine.status {
        case .denied:
            notice(symbol: "mic.slash.fill", text: "Microphone access is off, so the tuner can't hear your instrument.",
                   action: "Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
        case .unavailable:
            notice(symbol: "mic.badge.xmark", text: "No microphone is available right now.", action: nil, perform: {})
        case .idle, .listening:
            EmptyView()
        }
    }

    private func notice(symbol: String, text: String, action: String?, perform: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label(text, systemImage: symbol)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let action {
                Button(action, action: perform)
                    .font(Theme.Typeface.callout.weight(.bold))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tapTarget)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: Theme.Spacing.md, fill: Theme.dangerSoft)
    }

    private var allTunedBanner: some View {
        Label("All strings in tune", systemImage: "checkmark.seal.fill")
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.onSuccess)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(Theme.success, in: .capsule)
            .neonGlow(Theme.success)
            .accessibilityIdentifier("tuner-all-tuned")
    }

    #if DEBUG
    /// Debug only: a small waveform button by AUTO. When on, tapping a string plays a slightly
    /// detuned test tone into the tuner, so the needle can be checked without an instrument.
    private var testToneButton: some View {
        Button { testTone.toggle() } label: {
            Image(systemName: "waveform.path")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(testTone ? Theme.onAccent : Theme.muted)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(testTone ? Theme.accent : Theme.surface, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Test tone")
        .accessibilityValue(testTone ? "On" : "Off")
        .accessibilityHint("When on, tapping a string plays a detuned tone into the tuner")
        .accessibilityIdentifier("tuner-test-tone")
    }
    #endif

    // MARK: Actions

    private var listenKey: String { "\(scenePhase == .active)" }

    private func listen() async {
        guard scenePhase == .active else {
            engine.stop()
            return
        }
        await engine.start()
        await withTaskCancellationHandler {
            while !Task.isCancelled { try? await Task.sleep(for: .seconds(60)) }
        } onCancel: {
            Task { @MainActor in engine.stop() }
        }
    }

    private func configure() {
        engine.configure(notes: model.tuning.notes, a4: model.a4, auto: model.autoMode)
    }

    private func tapString(_ index: Int) {
        #if DEBUG
        if testTone {
            engine.select(string: index, playReference: false)
            engine.playTestTone(string: index, detuneCents: index.isMultiple(of: 2) ? -32 : 27)
            return
        }
        #endif
        if model.autoMode { model.autoMode = false }
        engine.select(string: index, playReference: true)
    }
}
