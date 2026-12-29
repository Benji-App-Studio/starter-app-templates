import SwiftUI

/// The two treat pills and the sounds button: a bare speaker, no chrome, like the art buttons.
struct RoomTopBar: View {
    @Environment(RoomStore.self) private var room
    /// Treats already in the wallet that are still on their way to the pills.
    let held: Reward
    /// Set on the night sky, where the setup panel has its own sound choice.
    let isDark: Bool
    let onCookies: () -> Void
    let onPies: () -> Void
    let onSounds: () -> Void
    /// Where each pill's icon sits, for treats to fly to.
    let onPill: (Currency, CGPoint) -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            pill(.cookies, amount: room.state.cookies - held.cookies, onPlus: onCookies)
            pill(.pies, amount: room.state.pies - held.pies, onPlus: onPies)
            Spacer(minLength: 0)
            if !isDark {
                Button(action: onSounds) {
                    Image(systemName: room.state.sounds ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 22, weight: .bold))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(Theme.onSky, Theme.coral)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Sounds")
                .transition(.opacity)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private func pill(_ currency: Currency, amount: Int, onPlus: @escaping () -> Void) -> some View {
        CurrencyPill(currency: currency, amount: max(0, amount), onPlus: onPlus)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                onPill(currency, CGPoint(x: frame.minX + Theme.Spacing.sm + Theme.Size.pillIcon / 2, y: frame.midY))
            }
    }
}
