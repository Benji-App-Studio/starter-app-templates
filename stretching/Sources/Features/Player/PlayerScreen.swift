import SwiftUI

/// A class while it runs: your stripe being woven at the top, Noa on her mat in the middle of the room,
/// and on the floor in front of her the pose, what to do, and the controls.
struct PlayerScreen: View {
    let player: ClassPlayer
    /// Where the floor should start, for the room behind this screen.
    @Binding var horizon: CGFloat?
    /// False before the class has come in, and again while it leaves.
    let isIn: Bool
    let onEnd: () -> Void
    let onDiscard: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmsEnd = false
    @State private var showsVoice = false
    /// True while the "End this class?" prompt holds the clock for you.
    @State private var heldForPrompt = false
    @State private var isEnding = false

    /// With Reduce Motion the parts fade in where they are.
    private func away(_ distance: CGFloat) -> CGFloat { isIn || reduceMotion ? 0 : distance }

    var body: some View {
        VStack(spacing: 0) {
            topBar
                .padding(.horizontal, Theme.Spacing.gutter)
                .offset(y: away(-180))
            if let part = player.part {
                PlayerStage(pose: part.pose, side: part.side, isPlaying: !player.isPaused)
                    .frame(minHeight: typeSize.isAccessibilitySize ? 150 : 200)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                        withAnimation(Motion.animation(Motion.arrive, reduceMotion: reduceMotion)) {
                            horizon = frame.maxY - PlayerStage.horizon(in: frame.size)
                        }
                    }
                    .offset(x: away(480))
                VStack(spacing: Theme.Spacing.md) {
                    PoseWords(part: part, caption: player.coach.caption)
                    controls(for: part)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xs)
                .offset(y: away(460))
            }
        }
        .opacity(isIn || !reduceMotion ? 1 : 0)
        // The clock waits while the prompt is open, and goes on if you keep going.
        .onChange(of: confirmsEnd) { _, isShown in
            guard !isShown, heldForPrompt else { return }
            heldForPrompt = false
            if !isEnding { player.resume() }
        }
        // A new pose is a medium tap and the second side a heavier one, so you can feel the difference
        // with your eyes closed. The last three seconds are light ticks.
        .sensoryFeedback(trigger: player.index) { _, _ in
            switch player.part?.kind {
            case .move: .impact(weight: .medium)
            case .turn: .impact(weight: .heavy)
            default: .impact(weight: .light)
            }
        }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: player.secondsLeft) { _, new in
            !player.isPaused && player.part?.kind == .hold && (1...3).contains(new)
        }
        .sheet(isPresented: $showsVoice) { VoiceSheet() }
        .confirmationDialog("End this class?", isPresented: $confirmsEnd, titleVisibility: .visible) {
            if !player.holdsDone.isEmpty {
                Button("End and save") { isEnding = true; onEnd() }
            }
            Button("End without saving", role: .destructive) { isEnding = true; onDiscard() }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text(player.holdsDone.isEmpty ? "Nothing is saved until you finish a pose." : "The time you stretched counts toward your mat.")
        }
    }

    // MARK: Top

    private var topBar: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                round("xmark", label: "End class") {
                    if !player.isPaused {
                        player.pause()
                        heldForPrompt = true
                    }
                    confirmsEnd = true
                }
                VStack(spacing: 0) {
                    Text(player.launch.stretchClass.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.Player.ink)
                        .minimumScaleFactor(0.8)
                    if let part = player.part {
                        Text("Pose \(part.poseIndex + 1) of \(player.poseCount) · \(timeLeft) left")
                            .font(Theme.Typeface.caption)
                            .monospacedDigit()
                            .foregroundStyle(Theme.Player.secondary)
                            .contentTransition(.identity)
                    }
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
                round(player.coach.level == .off ? "speaker.slash.fill" : "speaker.wave.2.fill", label: "Noa's voice") {
                    showsVoice = true
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            StripeBar(stripes: [MatStripe(color: player.launch.stretchClass.category.thread, weight: 1)], value: player.classProgress)
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private var timeLeft: String {
        Duration.seconds(player.remainingSeconds).formatted(.time(pattern: .minuteSecond))
    }

    private func round(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.Player.ink)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.Player.control, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    // MARK: Controls

    private func controls(for part: ClassPart) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xl) {
                control("backward.end.fill", label: "Previous pose") { player.previous() }
                HoldRing(player: player)
                control("forward.end.fill", label: "Next pose") { player.next() }
            }
            PlayerPill(title: part.kind == .hold ? "15 seconds longer" : "I'm in position") {
                part.kind == .hold ? player.holdLonger() : player.startHold()
            }
            .sensoryFeedback(.selection, trigger: part.kind)
            Text(nextLine(for: part))
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.Player.secondary)
                .lineLimit(1)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func nextLine(for part: ClassPart) -> String {
        if part.side == 1 { return "Then the other side" }
        return player.nextPose.map { "Then \($0.name)" } ?? "The last pose"
    }

    private func control(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.Player.ink)
                .frame(width: 56, height: 56)
                .background(Theme.Player.control, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
