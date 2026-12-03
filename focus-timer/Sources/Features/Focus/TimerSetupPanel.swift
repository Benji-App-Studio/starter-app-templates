import SwiftUI

/// The timer device out on the counter: minutes, the strict switch for focus, START and BACK.
struct TimerSetupPanel: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    let phase: TimerPhase
    let onStart: (Int) -> Void
    let onBack: () -> Void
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
            FocusBoardButton(title: "START", width: Theme.Size.focusBoard * 0.85) {
                onStart(phase == .focus ? room.state.focusMinutes : room.state.breakMinutes)
            }
            Button("BACK", action: onBack)
                .buttonStyle(.ink(.coral, height: Theme.Size.smallButton, fullWidth: false))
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
