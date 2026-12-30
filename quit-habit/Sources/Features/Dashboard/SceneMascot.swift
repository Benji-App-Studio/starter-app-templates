import SwiftUI

/// Nimbus on the hill with a speech bubble beside him. When he walks on he leans into the wind, and his
/// new line is blown in.
struct SceneMascot: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let line: String
    let art: Art
    let steps: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                bubble
                    .frame(maxWidth: .infinity, alignment: .trailing)
                if !typeSize.isAccessibilitySize {
                    art.image
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.sceneMascot, height: Theme.Size.sceneMascot, alignment: .bottom)
                        .keyframeAnimator(initialValue: 0.0, trigger: reduceMotion ? 0 : steps) { view, lean in
                            view.rotationEffect(.degrees(lean), anchor: .bottom)
                        } keyframes: { _ in
                            CubicKeyframe(-7, duration: 0.22)
                            CubicKeyframe(5, duration: 0.30)
                            CubicKeyframe(-3, duration: 0.26)
                            CubicKeyframe(0, duration: 0.30)
                        }
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: steps)
        .accessibilityHint("Nimbus says something new")
    }

    private var bubble: some View {
        ZStack {
            Text(line)
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .id(line)
                .transition(GustTransition())
                .gust()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .clipShape(.rect(cornerRadius: Theme.Radius.bubble))
        .background(Theme.surface.raised, in: BubbleShape(tail: typeSize.isAccessibilitySize ? .none : .trailing, position: 0.6))
        .animation(Motion.reduced(Motion.turn, reduceMotion: reduceMotion), value: line)
    }
}
