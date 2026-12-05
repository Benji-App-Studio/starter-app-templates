import SwiftUI

/// The tinted top of a routine or course page: the name, a pill, and the picture on the right.
struct DetailHero: View {
    let title: String
    let pill: String
    let art: String
    let tint: Tint

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Pill(text: pill, symbol: "clock")
            }
            .padding(.bottom, Theme.Spacing.xl + Theme.Radius.card)
            .frame(maxWidth: .infinity, alignment: .leading)
            ArtImage(name: art).frame(width: 150, height: 170)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.section)
        .background(tint.color.ignoresSafeArea(edges: .top))
    }
}
