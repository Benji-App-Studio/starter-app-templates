import SwiftUI

/// The four coloured cards at the top of Journal: track a mood, or start a guided prompt.
struct PromptCards: View {
    let open: (ActivitySheet) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.sm) {
                card(title: "Track Your Mood", subtitle: "Add new journal entry.", symbol: "face.smiling",
                     fill: Theme.Tint.sun, ink: Theme.Tint.sunInk) { open(ActivitySheet(page: .newMood(day: .now, level: nil), source: ActivitySheet.prompt(nil))) }
                    .zoomSource(ActivitySheet.prompt(nil))
                ForEach(JournalKind.allCases) { kind in
                    card(title: kind.title, subtitle: kind.subtitle, symbol: kind.symbol, fill: kind.tint, ink: kind.ink) {
                        open(ActivitySheet(page: .newJournal(kind, day: .now), source: ActivitySheet.prompt(kind)))
                    }
                    .zoomSource(ActivitySheet.prompt(kind))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
    }

    private func card(title: String, subtitle: String, symbol: String, fill: Color, ink: Color,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Image(systemName: symbol)
                    .font(.system(.footnote, weight: .bold))
                    .dynamicTypeSize(...Theme.Size.circleSymbolType)
                    .foregroundStyle(fill)
                    .frame(width: Theme.Size.promptIcon, height: Theme.Size.promptIcon)
                    .background(ink, in: .circle)
                Spacer(minLength: Theme.Spacing.xs)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(ink)
                    .lineLimit(1)
                Text(subtitle)
                    .font(Theme.Typeface.tiny)
                    .foregroundStyle(ink.opacity(0.85))
                    .lineLimit(1)
            }
            .padding(Theme.Spacing.sm)
            // The card gets wider with larger text, so its words are never cut.
            .fixedSize(horizontal: true, vertical: false)
            .frame(minWidth: Theme.Size.promptWidth, alignment: .leading)
            .dynamicTypeSize(...Theme.Size.fixedControlType)
            .frame(minHeight: Theme.Size.promptHeight)
            .background(fill, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(ink.opacity(0.35), lineWidth: 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
    }
}
