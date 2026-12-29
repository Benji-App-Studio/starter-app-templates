import SwiftUI

/// Sounds in one place: the effects switch, and the background sound for focus with its own volume.
/// The picked sound plays while the card is up, so choosing is hearing.
struct SoundCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(FocusTimer.self) private var timer
    let onClose: () -> Void

    var body: some View {
        @Bindable var room = room
        CardShell(title: "SOUNDS", onClose: onClose) {
            Text("WHILE THE OVEN IS ON")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.inkSoft)
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(Ambience.allCases) { tile($0) }
            }
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "speaker.fill")
                InkSlider(value: $room.state.ambienceVolume, label: "Background volume")
                Image(systemName: "speaker.wave.3.fill")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Theme.ink)
            .opacity(room.state.ambience == .off ? Theme.Opacity.disabled : 1)
            .disabled(room.state.ambience == .off)
            SettingsSwitch(title: "SOUND EFFECTS", isOn: $room.state.sounds)
        }
        .animation(Motion.quick, value: room.state.ambience)
        .sensoryFeedback(.selection, trigger: room.state.ambience)
        .onAppear { timer.previewAmbience(true) }
        .onDisappear { timer.previewAmbience(false) }
        .onChange(of: room.state.ambience) { timer.previewAmbience(true) }
        .onChange(of: room.state.ambienceVolume) { timer.previewAmbience(true) }
    }

    private func tile(_ ambience: Ambience) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        let isPicked = room.state.ambience == ambience
        return Button { room.state.ambience = ambience } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: ambience.symbol)
                    .font(.system(size: 20, weight: .bold))
                    .frame(height: 24)
                Text(ambience.title)
                    .font(Theme.Typeface.aside)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Typeface.fit)
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.soundTile)
            .background(shape.fill(isPicked ? Theme.honey : Theme.creamDeep))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: isPicked ? Theme.Stroke.ink : Theme.Stroke.thin))
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}
