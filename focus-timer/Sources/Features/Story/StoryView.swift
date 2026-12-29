import SwiftUI

/// The opening story: a welcome card, then one step at a time with the pet talking on its cloud, a
/// single answer button at the bottom, and the way back at the top. The notification prompt appears
/// once over the welcome.
struct StoryView: View {
    @Environment(AppModel.self) private var model
    @Environment(RoomStore.self) private var room
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Nil while the welcome card shows.
    @State private var index: Int?
    @State private var name = ""
    @State private var bake = FirstBake()
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            if let index {
                StoryTopBar(step: index + 1, count: StoryConfig.beats.count, onBack: goBack)
                    .opacity(bake.isOn ? 0 : 1)
                    .disabled(bake.isOn)
                    .transition(.opacity)
            }
            ZStack {
                if let beat {
                    StoryBeatView(beat: beat, name: room.petName, skin: room.skin, bake: bake, nameText: $name, nameFocused: $nameFocused)
                        .id(beat.id)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                } else {
                    StoryWelcome()
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            answer
                .padding(.horizontal, Theme.Spacing.gutter)
                // One fixed spot on every step, up over the bottom cloud, so the thumb never hunts.
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, nameFocused ? Theme.Spacing.md : Theme.Size.storyButtonLift)
        }
        .background {
            ZStack {
                SkyBackground(clouds: !bake.isOn)
                if bake.isOn {
                    Theme.focusTint.ignoresSafeArea().transition(.opacity)
                    NightStars().transition(.opacity)
                }
            }
        }
        .animation(Motion.step, value: index)
        .animation(Motion.tint, value: bake.isOn)
        .sensoryFeedback(trigger: index) { _, new in
            new.map { StoryConfig.beats[$0].sound == .done } == true ? .success : .selection
        }
        .task { await askForAlerts() }
        .onAppear { name = room.petName }
    }

    private var beat: StoryBeat? { index.map { StoryConfig.beats[$0] } }

    @ViewBuilder
    private var answer: some View {
        if let beat, beat.asks == .bake {
            VStack(spacing: Theme.Spacing.md) {
                CookieBar(share: bake.share, isDark: bake.isOn)
                    .accessibilityHidden(true)
                // Holding is the point, so a tap does nothing; assistive taps bake without holding.
                Button(beat.button) {}
                    .buttonStyle(.hold { $0 ? bake.start(then: advance) : bake.letGo() })
                    .accessibilityAction { bake.start(then: advance) }
                    .accessibilityHint("Bakes the first cookie")
            }
            .transition(.opacity)
        } else {
            Button(beat?.button ?? StoryConfig.welcomeButton, action: advance)
                .buttonStyle(.compact())
                .accessibilityHint(index == nil ? "Starts the story" : "")
                // A new button for each step: the next answer is there at once, and two labels of
                // different widths never blend while the press comes up.
                .id(beat?.id)
                .transition(.identity)
        }
    }

    private func advance() {
        if beat?.asks == .name {
            room.rename(name)
            name = room.petName
            nameFocused = false
        }
        let next = index.map { $0 + 1 } ?? 0
        guard next < StoryConfig.beats.count else {
            model.storyDone = true
            return
        }
        go(to: next)
        SoundEffects.play(StoryConfig.beats[next].sound, enabled: room.state.sounds)
    }

    private func goBack() {
        nameFocused = false
        guard let index else { return }
        go(to: index == 0 ? nil : index - 1)
    }

    private func go(to step: Int?) {
        bake.reset()
        index = step
    }

    /// The one launch prompt: shown over the welcome card, like the system asks on first open.
    /// When iOS already allows alerts (a reset app), the ding simply starts on.
    private func askForAlerts() async {
        switch await SessionAlerts.currentPermission() {
        case .granted:
            room.state.alerts = true
        case .notAsked:
            try? await Task.sleep(for: .milliseconds(600))
            room.state.alerts = await SessionAlerts.requestPermission() == .granted
        case .denied, .needsSettings:
            break
        }
    }
}
