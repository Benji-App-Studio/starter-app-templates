import SwiftUI

/// The dark player: overall progress and time left, Noa moving in the pose, its name and cue,
/// the hold countdown, and the controls (previous, back 15, play or pause, ahead 15, next).
struct PlayerScreen: View {
    let player: ClassPlayer
    let onEnd: () -> Void
    let onDiscard: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var confirmsEnd = false
    @State private var breathing = false
    /// True while the "End this class?" prompt holds the clock for you.
    @State private var heldForPrompt = false
    @State private var isEnding = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            topBar
            if typeSize.isAccessibilitySize {
                // Large text: the bar stays put and everything below it scrolls, so nothing is
                // squeezed or pushed under the status bar.
                ScrollView {
                    poseContent.padding(.bottom, Theme.Spacing.sm)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            } else {
                poseContent
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.sm)
        .onAppear { startBreathing() }
        // The clock waits while the prompt is open, and goes on if you keep going.
        .onChange(of: confirmsEnd) { _, isShown in
            guard !isShown, heldForPrompt else { return }
            heldForPrompt = false
            if !isEnding { player.resume() }
        }
        .onChange(of: player.isPaused) { _, _ in startBreathing() }
        .onChange(of: reduceMotion) { _, _ in startBreathing() }
        // A new pose is a medium tap; switching to the second side is a heavier one, so you can
        // feel the difference with your eyes closed.
        .sensoryFeedback(trigger: player.index) { _, _ in
            player.segment?.side == 2 ? .impact(weight: .heavy) : .impact(weight: .medium)
        }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: player.secondsLeft) { _, new in
            !player.isPaused && (1...3).contains(new)
        }
        .confirmationDialog("End this class?", isPresented: $confirmsEnd, titleVisibility: .visible) {
            if player.holdsDone > 0 {
                Button("End and save") { isEnding = true; onEnd() }
            }
            Button("End without saving", role: .destructive) { isEnding = true; onDiscard() }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text(player.holdsDone > 0 ? "The poses you finished count toward your points." : "Nothing is saved until you finish a pose.")
        }
    }

    private var poseContent: some View {
        VStack(spacing: Theme.Spacing.md) {
                if let segment = player.segment {
                    ZStack(alignment: .topLeading) {
                        // The breathing scale sits on this container, which stays put, so it keeps
                        // running while each new pose fades in inside it.
                        ZStack {
                            // The second side shows the figure mirrored, so it matches what you do.
                            PoseMotion(art: segment.pose.art, isPlaying: !player.isPaused)
                                .scaleEffect(x: segment.side == 2 ? -1 : 1, y: 1)
                                .id("\(segment.pose.id)-\(segment.side ?? 0)")
                                .transition(.opacity)
                        }
                        .padding(Theme.Spacing.lg)
                        // A pose with a clip moves by itself. Only a still drawing breathes.
                        .scaleEffect(breathing && !hasClip(segment.pose.art) ? Motion.breathScale : 1)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.Player.stage, in: .rect(cornerRadius: Theme.Radius.card))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Noa in \(segment.pose.name)")
                        if let side = segment.side {
                            Text(side == 1 ? "First side" : "Second side")
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.Player.background)
                                .padding(.horizontal, Theme.Spacing.sm)
                                .padding(.vertical, Theme.Spacing.xxs)
                                .background(Theme.Player.accent, in: .capsule)
                                .padding(Theme.Spacing.sm)
                                .contentTransition(.opacity)
                        }
                    }
                    .frame(height: typeSize.isAccessibilitySize ? 220 : nil)
                    .frame(maxHeight: .infinity)
                    .animation(Motion.step, value: segment.pose.id)
                    .animation(Motion.step, value: segment.side)

                    VStack(spacing: Theme.Spacing.xs) {
                        Text(segment.kind == .ready ? "Get ready: \(segment.pose.name)" : segment.pose.name)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.Player.ink)
                            .multilineTextAlignment(.center)
                            .contentTransition(.opacity)
                            .accessibilityAddTraits(.isHeader)
                        Text(segment.pose.cue)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.Player.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .animation(Motion.step, value: player.index)

                    HoldRing(seconds: player.secondsLeft, progress: player.segmentProgress, isPaused: player.isPaused)

                    controls

                    if segment.side == 1 {
                        Text("Next: the second side")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.Player.secondary)
                    } else if let next = player.nextPose {
                        Text("Next: \(next.name)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.Player.secondary)
                    }
                }
        }
    }

    private var topBar: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Button {
                    if !player.isPaused {
                        player.pause()
                        heldForPrompt = true
                    }
                    confirmsEnd = true
                } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.Player.ink)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .background(Theme.Player.control, in: .circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("End class")
                Spacer()
                VStack(spacing: 0) {
                    Text(player.launch.stretchClass.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.Player.ink)
                        .lineLimit(1)
                    if let segment = player.segment {
                        Text("Pose \(segment.poseIndex + 1) of \(player.poseCount)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.Player.secondary)
                    }
                }
                Spacer()
                Text(Duration.seconds(player.remainingSeconds).formatted(.time(pattern: .minuteSecond)))
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.Player.ink)
                    .frame(minWidth: Theme.Size.tapTarget)
                    .accessibilityLabel(Duration.seconds(player.remainingSeconds).formatted(.units(allowed: [.minutes, .seconds], width: .wide)) + " left in class")
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            ProgressBar(value: player.classProgress, tint: Theme.Player.accent, height: 4)
                .accessibilityLabel("Class progress")
        }
    }

    private var controls: some View {
        HStack(spacing: Theme.Spacing.md) {
            control("backward.end.fill", label: "Previous pose") { player.previous() }
            control("gobackward.15", label: "Back 15 seconds") { player.seek(by: -15) }
            Button { player.togglePause() } label: {
                Image(systemName: player.isPaused ? "play.fill" : "pause.fill")
                    .font(.title.weight(.semibold))
                    .foregroundStyle(Theme.Player.background)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 72, height: 72)
                    .background(Theme.Player.accent, in: .circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(player.isPaused ? "Play" : "Pause")
            .sensoryFeedback(.selection, trigger: player.isPaused)
            control("goforward.15", label: "Ahead 15 seconds") { player.seek(by: 15) }
            control("forward.end.fill", label: "Next pose") { player.next() }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func control(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.Player.ink)
                .frame(width: 48, height: 48)
                .background(Theme.Player.control, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    /// True when the pose plays a clip, which is not the case with Reduce Motion on.
    private func hasClip(_ art: String) -> Bool {
        !reduceMotion && PoseClips.url(art: art) != nil
    }

    /// A pose with no clip: Noa's drawing grows a little on each in-breath while the class runs.
    /// Paused or with Reduce Motion on, she holds still.
    private func startBreathing() {
        let shouldBreathe = !reduceMotion && !player.isPaused
        if shouldBreathe {
            withAnimation(Motion.breath) { breathing = true }
        } else {
            withAnimation(Motion.quick) { breathing = false }
        }
    }
}
