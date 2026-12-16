import SwiftUI

/// A pastel watercolour tile with the guide's name in script.
struct GuideTile: View {
    let guide: TutorialContent.Guide

    var body: some View {
        ZStack {
            Image(decorative: "WashTile")
                .resizable()
                .foregroundStyle(Theme.color(guide.colorIndex).opacity(0.35))
            // Two lines of script, like a hand-lettered card; the swashes get room on every side.
            Text(guide.title)
                .font(Theme.Typeface.scriptSmall)
                .foregroundStyle(Theme.ink.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
                .padding(Theme.Spacing.xs)
                .padding(.horizontal, Theme.Spacing.lg)
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the guide")
    }
}
