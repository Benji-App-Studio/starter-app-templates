import SwiftUI

/// Full-screen playback: one affirmation at a time with segment progress, pause, loop and read-aloud.
/// Closing mid-session asks first; the end shows "Session complete" with a nudge to journal.
struct AffirmationPlayer: View {
    let title: String
    let items: [PlayerItem]
    var onComplete: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var isPaused = false
    @State private var loops = false
    @State private var readsAloud = false
    @State private var isFinished = false
    @State private var confirmsStop = false
    @State private var fill: Double = 0
    @State private var slideRun = 0
    @State private var speaker = Speaker()

    var body: some View {
        ZStack {
            Theme.night.ignoresSafeArea()
            if isFinished {
                SessionComplete(count: items.count) {
                    dismiss()
                }
                .transition(.opacity)
            } else if let item = current {
                slide(item)
                    .id(item.id)
                    .transition(.opacity)
                controls
            }
        }
        .animation(Motion.slideFade, value: index)
        .animation(Motion.screen, value: isFinished)
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .confirmationDialog("Stop listening?", isPresented: $confirmsStop, titleVisibility: .visible) {
            Button("Stop", role: .destructive) { dismiss() }
            Button("Keep listening", role: .cancel) { isPaused = false }
        } message: {
            Text("You are \(index + 1) of \(items.count) into this session.")
        }
        .task(id: SlideKey(index: index, isPaused: isPaused, isFinished: isFinished, run: slideRun)) {
            await play()
        }
        .onDisappear { speaker.stop() }
        .sensoryFeedback(.selection, trigger: index)
        .sensoryFeedback(.success, trigger: isFinished)
    }

    private var current: PlayerItem? {
        items.indices.contains(index) ? items[index] : nil
    }

    private func slide(_ item: PlayerItem) -> some View {
        ZStack {
            Color(hex: UInt32(item.background)).ignoresSafeArea()
            if let photo = item.photo {
                PhotoView(data: photo, maxPixel: 1200)
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.35).ignoresSafeArea())
            }
            Text(item.text)
                .font(Theme.Typeface.affirmation)
                .foregroundStyle(Color(hex: UInt32(item.foreground)))
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xxl)
                .shadow(color: .black.opacity(item.photo == nil ? 0 : 0.4), radius: 6)
                .accessibilityAddTraits(.updatesFrequently)
        }
    }

    private var controls: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(items.indices, id: \.self) { position in
                    Capsule()
                        .fill(.white.opacity(0.3))
                        .overlay(alignment: .leading) {
                            GeometryReader { proxy in
                                Capsule()
                                    .fill(.white)
                                    .frame(width: proxy.size.width * segmentFill(position))
                            }
                        }
                        .clipShape(.capsule)
                        .frame(height: 3)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .accessibilityElement()
            .accessibilityLabel("Affirmation \(index + 1) of \(items.count)")

            HStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Spacer()
                Button {
                    isPaused = true
                    confirmsStop = true
                } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Close")
            }
            .padding(.leading, Theme.Spacing.gutter)
            .padding(.trailing, Theme.Spacing.xs)

            HStack(spacing: 0) {
                Color.clear.contentShape(.rect).onTapGesture { step(-1) }
                    .accessibilityHidden(true)
                Color.clear.contentShape(.rect).onTapGesture { step(1) }
                    .accessibilityHidden(true)
            }

            HStack(spacing: Theme.Spacing.xl) {
                roundButton(loops ? "repeat.circle.fill" : "repeat", label: loops ? "Loop on" : "Loop off", isOn: loops) {
                    loops.toggle()
                }
                roundButton("backward.fill", label: "Previous") { step(-1) }
                    .disabled(index == 0)
                Button {
                    isPaused.toggle()
                } label: {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.title2)
                        .foregroundStyle(Theme.night)
                        .frame(width: 64, height: 64)
                        .background(.white, in: .circle)
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(isPaused ? "Play" : "Pause")
                roundButton("forward.fill", label: "Next") { step(1) }
                roundButton(readsAloud ? "speaker.wave.2.fill" : "speaker.slash", label: readsAloud ? "Read aloud on" : "Read aloud off", isOn: readsAloud) {
                    readsAloud.toggle()
                    slideRun += 1
                }
            }
            .padding(.bottom, Theme.Spacing.lg)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .sensoryFeedback(.selection, trigger: isPaused)
    }

    private func roundButton(_ symbol: String, label: String, isOn: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.white.opacity(isOn ? 1 : 0.8))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(.white.opacity(isOn ? 0.25 : 0.1), in: .circle)
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func segmentFill(_ position: Int) -> Double {
        if position < index { return 1 }
        if position > index { return 0 }
        return fill
    }

    private func step(_ delta: Int) {
        let next = index + delta
        if next < 0 { return }
        if next >= items.count {
            if loops { index = 0 } else { complete() }
        } else {
            index = next
        }
        slideRun += 1
    }

    private func play() async {
        speaker.stop()
        guard !isPaused, !isFinished, let item = current else {
            // Paused: the bar empties at once and the slide starts over on Play.
            var reset = Transaction()
            reset.disablesAnimations = true
            withTransaction(reset) { fill = 0 }
            return
        }
        var voiceLength: TimeInterval?
        if let file = item.voiceFile, VoiceStore.exists(file) {
            voiceLength = speaker.play(file: file)
        } else if readsAloud {
            speaker.speak(item.text)
        }
        let duration = item.duration(voiceLength: voiceLength)
        fill = 0
        withAnimation(.linear(duration: duration)) { fill = 1 }
        try? await Task.sleep(for: .seconds(duration))
        guard !Task.isCancelled else { return }
        step(1)
    }

    private func complete() {
        speaker.stop()
        isFinished = true
        onComplete()
    }
}

private struct SlideKey: Hashable {
    let index: Int
    let isPaused: Bool
    let isFinished: Bool
    let run: Int
}
