import SwiftUI

/// The two how-to cards shown the first time the canvas opens, and again from the menu.
struct TutorialCard: View {
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = 0

    private struct Page {
        let symbol: String
        let cover: String
        let title: String
        let body: String
        let button: String
    }

    private let pages = [
        Page(symbol: "hand.tap.fill", cover: "cover-flowers", title: "Coloring with Fill",
             body: "With the Fill tool, tap anywhere to fill an area with color.", button: "Next"),
        Page(symbol: "hand.pinch.fill", cover: "cover-mandalas", title: "Pan and Zoom",
             body: "Pinch with two fingers to zoom. Drag with two fingers to move the page.", button: "Start Coloring"),
    ]

    var body: some View {
        let page = pages[step]
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                CircleButton(systemImage: "xmark", label: "Close", action: onDone)
            }
            Spacer(minLength: 0)
            Image(decorative: page.cover)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: 300)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: page.symbol)
                        .font(.system(size: 64))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 6, y: 2)
                        .padding(Theme.Spacing.lg)
                }
                .id(step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            VStack(spacing: Theme.Spacing.xs) {
                Text(page.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text(page.body)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .id("text-\(step)")
            .transition(.opacity)
            PillButton(title: page.button, expands: false) {
                if step + 1 < pages.count {
                    step += 1
                } else {
                    onDone()
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .animation(Motion.step, value: step)
    }
}
