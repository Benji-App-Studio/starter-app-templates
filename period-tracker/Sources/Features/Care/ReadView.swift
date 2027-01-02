import SwiftUI

/// A short read: a picture that moves, and a few paragraphs.
struct ReadView: View {
    let article: Article
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var open = 0.0

    var body: some View {
        SheetPage(title: article.title, note: article.section) {
            art.frame(height: 210).frame(maxWidth: .infinity).padding(.vertical, Theme.Spacing.xs).background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
            ForEach(Array(article.slides.enumerated()), id: \.offset) { _, text in
                Text(text).font(Theme.Typeface.body).lineSpacing(4).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
            }
            Text("General information, not medical advice.").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
        }
    }

    @ViewBuilder private var art: some View {
        switch article.art {
        case .posy(let pose): PosyView(pose: pose)
        case .flower:
            FlowerDrawing(petals: Self.cycle, palette: .living(accent: scheme == .dark ? AppConfig.accentDark : AppConfig.accentLight, isDark: scheme == .dark), open: open)
                .onAppear { withAnimation(reduceMotion ? nil : .timingCurve(0.3, 0, 0.2, 1, duration: 3.2).delay(0.4)) { open = 28 } }
                .accessibilityHidden(false)
                .accessibilityLabel("A flower with 28 petals. Five rose ones for the period, seven gold ones for the fertile days.")
        }
    }

    /// A cycle from the book: 28 days, ovulation 14 days before the end.
    static let cycle: [Petal] = (0..<28).map { day in Petal(kind: day < 5 ? .rose : day == 14 ? .bloom : (9...15).contains(day) ? .gold : .plain) }
}
