import SwiftUI

/// Pins the mini player to the bottom of a tab, above the tab bar, while a sound plays.
private struct MiniPlayerInset: ViewModifier {
    @Environment(SoundPlayer.self) private var sounds
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if sounds.current != nil {
                    MiniPlayer()
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.bottom, Theme.Spacing.xs)
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: sounds.current)
    }
}

extension View {
    func miniPlayerInset() -> some View {
        modifier(MiniPlayerInset())
    }
}
