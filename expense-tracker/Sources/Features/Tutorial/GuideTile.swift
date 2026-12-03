import SwiftUI

/// A pastel watercolour tile with the guide's name in script.
struct GuideTile: View {
    let guide: TutorialContent.Guide

    var body: some View {
        ZStack {
            Image("WashTile")
                .resizable()
                .foregroundStyle(Theme.color(guide.colorIndex).opacity(0.35))
            ScriptTitle(guide.title, font: Theme.Typeface.scriptSmall)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xs)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 104)
        .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the guide")
    }
}
