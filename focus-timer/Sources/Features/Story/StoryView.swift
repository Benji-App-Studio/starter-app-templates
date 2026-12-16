import SwiftUI

/// The opening story: a welcome card, then one beat at a time with the pet talking on its cloud
/// and a single answer button at the bottom. The notification prompt appears once over the welcome.
struct StoryView: View {
    @Environment(AppModel.self) private var model
    @Environment(RoomStore.self) private var room
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Nil while the welcome card shows.
    @State private var index: Int?
    @State private var name = ""
    @FocusState private var nameFocused: Bool

    var body: some View {
        ZStack {
            SkyBackground()
            Group {
                if let index {
                    StoryBeatView(beat: StoryConfig.beats[index], name: room.petName, skin: room.skin, nameText: $name, nameFocused: $nameFocused)
                        .id(index)
                } else {
                    StoryWelcome()
                }
            }
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .safeAreaInset(edge: .bottom) {
            Button(buttonTitle, action: advance)
                .buttonStyle(.compact())
                .padding(.horizontal, Theme.Spacing.gutter)
                // One fixed spot on every beat, up over the bottom cloud, so the thumb never hunts.
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Size.storyButtonLift)
                .accessibilityHint(index == nil ? "Starts the story" : "")
        }
        .animation(Motion.step, value: index)
        .task { await askForAlerts() }
        .onAppear { name = room.petName }
    }

    private var buttonTitle: String {
        guard let index else { return StoryConfig.welcomeButton }
        return StoryConfig.beats[index].button
    }

    private func advance() {
        guard let current = index else {
            index = 0
            return
        }
        if StoryConfig.beats[current].asksName {
            room.rename(name)
            name = room.petName
            nameFocused = false
        }
        if current + 1 < StoryConfig.beats.count {
            index = current + 1
        } else {
            model.storyDone = true
        }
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
