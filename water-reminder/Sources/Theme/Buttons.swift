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

/// The one main action of a page. On water it is white, on a card it has the colour of the water.
struct MainButton: View {
    enum Ground { case water, card }

    let title: String
    var ground: Ground = .water
    var isWorking = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.button)
                    .multilineTextAlignment(.center)
                    .opacity(isWorking ? 0 : 1)
                if isWorking { ProgressView().tint(foreground) }
            }
            .foregroundStyle(foreground)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
            .background(ground == .water ? Color.white : Theme.accent, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(SinkStyle())
        .disabled(isWorking)
    }

    private var foreground: Color { ground == .water ? Color(hex: 0x0B2A38) : Theme.onAccent }
}

/// The quiet second action under or beside a main button.
struct QuietButton: View {
    let title: String
    var color: Color = .white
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
    /// The name in a menu picker ends where the row ends, and stays on one line.
    func rowMenu() -> some View { labelsHidden().fixedSize().padding(.trailing, -12) }
}
