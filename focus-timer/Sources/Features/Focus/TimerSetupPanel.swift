import SwiftUI

/// The timer device set over the room: minutes, and the strict switch for focus. START and BACK
/// sit in the bottom bar (`SetupButtons`).
struct TimerSetupPanel: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    let phase: TimerPhase
    let onLocked: () -> Void

    var body: some View {
        @Bindable var room = room
        VStack(spacing: Theme.Spacing.sm) {
            if phase == .focus {
                TimerDevice(minutes: $room.state.focusMinutes, range: Economy.focusRange, step: Economy.focusStep)
                strictSwitch
            } else {
                TimerDevice(minutes: $room.state.breakMinutes, range: Economy.breakRange, step: Economy.breakStep, caption: "BREAK MINUTES")
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    /// Strict focus is a Pro setting; without Pro the switch explains and opens the paywall.
    private var strictSwitch: some View {
        @Bindable var room = room
        return Toggle(isOn: $room.state.strict) {
            Text(room.state.strict ? RoomCopy.strictOn : RoomCopy.strictOff)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
        }
        .toggleStyle(.ink)
        .padding(.horizontal, Theme.Spacing.md)
        .background(Capsule().fill(Theme.cream))
        .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
        .frame(maxWidth: Theme.Size.timerDevice)
        .onChange(of: room.state.strict) { _, on in
            guard on, !model.entitled else { return }
            room.state.strict = false
            onLocked()
        }
    }
}
