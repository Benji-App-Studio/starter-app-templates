import SwiftUI

/// The two treat pills and the sound switch.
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
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.pill, height: Theme.Size.pill)
                    .background(Circle().fill(Theme.cream))
                    .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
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
