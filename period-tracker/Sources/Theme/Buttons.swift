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

/// Symbol and words on one line. Where the button is too narrow for both, the symbol goes first; then the words break.
private struct ButtonWords: View {
    let title: String
    var symbol: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
                Text(title).lineLimit(1)
            }
            Text(title).lineLimit(1)
            Text(title).multilineTextAlignment(.center)
        }
        .font(Theme.Typeface.button)
    }
}

/// The one main action of a page.
struct MainButton: View {
    let title: String
    var symbol: String?
    var isWorking = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                ButtonWords(title: title, symbol: symbol)
                    .animation(nil, value: title)
                    .opacity(isWorking ? 0 : 1)
                if isWorking { ProgressView().tint(Theme.onAccent) }
            }
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
            .background(Theme.accent, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(SinkStyle())
        .disabled(isWorking)
    }
}

/// The second action beside or under a main button.
struct SideButton: View {
    let title: String
    var symbol: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ButtonWords(title: title, symbol: symbol)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
                .background(Theme.card, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(SinkStyle())
    }
}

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

/// A round button with a symbol: back, day before, day after.
struct RoundButton: View {
    let symbol: String
    let name: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 40, height: 40)
                .background(Theme.card, in: .circle)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.circle)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel(name)
    }
}

/// Two buttons beside each other, or one under the other when the text is very large.
struct ButtonPair<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        layout { content }
    }
}

extension View {
    /// The name in a menu picker ends where the row ends, and stays on one line. So it stops growing before it is wider
    /// than the card.
    func rowMenu() -> some View { labelsHidden().fixedSize().padding(.trailing, -12).dynamicTypeSize(...DynamicTypeSize.accessibility1) }
}
