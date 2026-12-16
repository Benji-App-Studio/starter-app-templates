import SwiftUI

/// A section interstitial on the section tint: art, serif title, body, Next.
struct InfoStep: View {
    let context: QuizContext
    let info: QuizInfo

    private var tint: Color { context.step.section?.tint ?? Theme.skyTint }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress, showsBar: false, background: tint,
                 alignment: info.centered ? .center : .leading) {
            if let art = info.art {
                Art(art, height: 200)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.md)
            }
            if let figure = info.figure {
                Text(figure)
                    .font(Theme.Typeface.bigNumber)
                    .foregroundStyle(Theme.accent)
            }
            Text(info.title(context.values))
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if let body = info.body(context.values) {
                Text(body)
                    .font(Theme.Typeface.lead)
                    .foregroundStyle(Theme.body)
            }
        } bar: {
            BottomActionBar(title: "Next", onBack: context.back, onPrimary: context.next)
        }
    }
}
