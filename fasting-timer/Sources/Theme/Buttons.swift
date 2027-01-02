import SwiftUI

/// A press answers at once: the face sinks a little. With Reduce Motion it only gets darker.
struct SinkStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// The one main action of a page.
struct MainButton: View {
    let title: String
    var isWorking = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.button)
                    .multilineTextAlignment(.center)
                    .animation(nil, value: title)
                    .opacity(isWorking ? 0 : 1)
                if isWorking { ProgressView().tint(Theme.onAccent) }
            }
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
            .background(Theme.accent, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(SinkStyle())
        .disabled(isWorking)
    }
}

/// The quiet second action under or beside a main button.
struct QuietButton: View {
    let title: String
    var color: Color = Theme.accentInk
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.strong)
                .multilineTextAlignment(.center)
                .foregroundStyle(color)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
    }
}

extension View {
    /// The name in a menu picker ends where the row ends, and stays on one line. So it stops growing before it is wider
    /// than the card.
    func rowMenu() -> some View { labelsHidden().fixedSize().padding(.trailing, -12).dynamicTypeSize(...DynamicTypeSize.accessibility1) }
}
