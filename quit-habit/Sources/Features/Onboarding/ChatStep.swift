import SwiftUI

/// Nimbus (and Pip) talking: each line a speech bubble from the character drawn above it.
struct ChatStep: View {
    let lines: [ChatLine]
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                ForEach(lines) { line in
                    VStack(spacing: Theme.Spacing.sm) {
                        Text(line.text)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                            .padding(Theme.Spacing.lg)
                            .frame(maxWidth: .infinity)
                            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.bubble))
                        line.art.image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: lines.count > 1 ? Theme.Size.hero * 0.7 : Theme.Size.hero, maxHeight: lines.count > 1 ? Theme.Size.hero * 0.7 : Theme.Size.hero)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", action: onContinue)
    }
}
