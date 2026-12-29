import SwiftUI

/// The timer device set over the room, the pet looking over it. For focus: one-tap lengths, what it is for, the background
/// sound, and whether the oven stays on or the phone stays down. START and BACK sit in the bottom
/// bar (`SetupButtons`).
struct TimerSetupPanel: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    let phase: TimerPhase
    let onTag: () -> Void
    let onSounds: () -> Void
    let onLocked: () -> Void
    /// Counts switches flipped, for a light tap.
    @State private var flips = 0

    var body: some View {
        // Shorter phones drop the pet first, then the one-tap lengths; the slider covers those.
        ViewThatFits(in: .vertical) {
            panel(showsPet: true, showsPresets: true)
            panel(showsPet: false, showsPresets: true)
            panel(showsPet: false, showsPresets: false)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
    }

    private func panel(showsPet: Bool, showsPresets: Bool) -> some View {
        @Bindable var room = room
        return VStack(spacing: Theme.Spacing.sm) {
            if showsPet {
                PetView(skin: room.skin, pose: phase == .focus ? .idle : .water, size: Theme.Size.peekingPet)
                    .padding(.bottom, -Theme.Size.peekingHidden - Theme.Spacing.sm)
            }
            if phase == .focus {
                TimerDevice(minutes: $room.state.focusMinutes, range: Economy.focusRange, step: Economy.focusStep)
                if showsPresets { presets }
                options
            } else {
                TimerDevice(minutes: $room.state.breakMinutes, range: Economy.breakRange, step: Economy.breakStep, caption: "BREAK MINUTES")
            }
        }
    }

    private var presets: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Economy.presets, id: \.self) { minutes in
                let isPicked = room.state.focusMinutes == minutes
                Button { room.state.focusMinutes = minutes } label: {
                    Text(minutes, format: .number)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(isPicked ? Theme.ink : Theme.onColor)
                        .frame(width: Theme.Size.presetWidth, height: Theme.Size.hit)
                        .background(Capsule().fill(isPicked ? Theme.honey : Theme.nightVeil))
                        .overlay(Capsule().strokeBorder(isPicked ? Theme.ink : Theme.nightLine, lineWidth: Theme.Stroke.thin))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("\(minutes) minutes")
                .accessibilityAddTraits(isPicked ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: room.state.focusMinutes)
    }

    private var options: some View {
        Grid(horizontalSpacing: Theme.Spacing.xs, verticalSpacing: Theme.Spacing.xs) {
            GridRow {
                SetupOption(title: "BAKING FOR", value: room.state.tag ?? TagConfig.none, action: onTag) {
                    TagDot(color: room.state.tag.map(room.color) ?? Theme.nightVeil, ring: room.state.tag == nil ? Theme.onColor : Theme.ink)
                }
                SetupOption(title: "SOUND", value: room.state.ambience.title, action: onSounds) {
                    Image(systemName: room.state.ambience.symbol)
                }
            }
            GridRow {
                SetupOption(title: "KEEP BAKING", value: room.state.keepBaking ? "UNTIL I STOP" : "OFF", isOn: room.state.keepBaking) {
                    room.state.keepBaking.toggle()
                    flips += 1
                } mark: { Image(systemName: "infinity") }
                SetupOption(title: "STRICT FOCUS", value: room.state.strict ? "ON" : "OFF", isOn: room.state.strict, action: toggleStrict) {
                    Image(systemName: model.entitled ? "hand.raised.fill" : "lock.fill")
                }
            }
        }
        .frame(maxWidth: Theme.Size.optionsMax)
    }

    /// Strict focus is a Pro setting; without Pro it explains and opens the paywall.
    private func toggleStrict() {
        guard model.entitled else {
            onLocked()
            return
        }
        room.state.strict.toggle()
        flips += 1
    }
}
