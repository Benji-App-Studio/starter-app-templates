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

/// Room at the end of a tab's scroll content while the mini player is up. The inset above is set
/// outside the navigation stack and does not reach the scroll view inside it, so without this
/// the last controls of a page stay under the player.
private struct MiniPlayerClearance: ViewModifier {
    @Environment(SoundPlayer.self) private var sounds

    func body(content: Content) -> some View {
        content.contentMargins(.bottom, sounds.current == nil ? 0 : Theme.Size.tapTarget + Theme.Spacing.md,
                               for: .scrollContent)
    }
}

extension View {
    func miniPlayerInset() -> some View {
        modifier(MiniPlayerInset())
    }

    /// For the root scroll view of each tab.
    func miniPlayerClearance() -> some View {
        modifier(MiniPlayerClearance())
    }
}
