import SwiftUI

/// Picks the one screen the app shows: the opening story, then the room. There is no hard paywall;
/// Pro is offered from inside the room.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(RoomStore.self) private var room
    @Environment(FocusTimer.self) private var timer
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            switch model.stage {
            case .story:
                StoryView()
                    .transition(.opacity)
            case .room:
                RoomView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .tint(Theme.accent)
        .dynamicTypeSize(...Theme.Typeface.limit)
        .sensoryFeedback(trigger: model.entitled) { old, new in
            !old && new ? .success : nil
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: timer.appReturned()
            case .background: timer.appLeft()
            default: break
            }
        }
        .onChange(of: idleTimerDisabled, initial: true) { _, disabled in
            UIApplication.shared.isIdleTimerDisabled = disabled
        }
    }

    /// Keep the screen on during a session when the setting asks for it.
    private var idleTimerDisabled: Bool {
        room.state.screenAlwaysOn && timer.state.session != nil
    }
}
