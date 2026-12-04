import SwiftUI

/// The four coloured cards at the top of Journal: track a mood, or start a guided prompt.
struct PromptCards: View {
    let open: (ActivitySheet) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.sm) {
                card(title: "Track Your Mood", subtitle: "Add new journal entry.", symbol: "face.smiling",
                     fill: Theme.Tint.sun, ink: Theme.Tint.sunInk) { open(.mood(nil)) }
                ForEach(JournalKind.allCases) { kind in
                    card(title: kind.title, subtitle: kind.subtitle, symbol: kind.symbol, fill: kind.tint, ink: kind.ink) {
                        open(.journal(kind, nil))
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
    }

    private func card(title: String, subtitle: String, symbol: String, fill: Color, ink: Color,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            .frame(width: Theme.Size.carouselCard, height: Theme.Size.carouselCard, alignment: .leading)
            .padding(Theme.Spacing.md)
            .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
    }
}
