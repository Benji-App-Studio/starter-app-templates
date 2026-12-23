import SwiftUI

/// The two treat pills and the sound switch: a bare speaker, no chrome, like the art buttons.
struct RoomTopBar: View {
    @Environment(RoomStore.self) private var room
    let onCookies: () -> Void
    let onPies: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            CurrencyPill(currency: .cookies, amount: room.state.cookies, onPlus: onCookies)
            CurrencyPill(currency: .pies, amount: room.state.pies, onPlus: onPies)
            Spacer(minLength: 0)
            Button(action: toggleSound) {
                Image(systemName: soundOn ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.system(size: 22, weight: .bold))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Theme.onSky, Theme.coral)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(soundOn ? "Sound on" : "Sound off")
            .accessibilityHint("Turns sound effects on or off")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private var soundOn: Bool { room.state.sounds }

    private func toggleSound() {
        room.state.sounds.toggle()
    }
}
