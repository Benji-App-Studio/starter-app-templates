import SwiftUI

/// One page of a lesson, command or article: Biscuit on a soft fill, the heading, the text and an
/// optional tip, and an optional footer (the lesson's "Was it helpful?").
struct PageView<Footer: View>: View {
    let page: LessonPage
    var fill: Color = Theme.accentSoft
    @ViewBuilder var footer: Footer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                if let pose = page.pose {
                    ArtTile(pose: pose, fill: fill, size: Theme.Size.heroArt)
                        .frame(maxWidth: .infinity)
                }
                Text(page.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(page.text)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                if let tip = page.tip {
                    Label {
                        Text(tip).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: "lightbulb.fill").foregroundStyle(Theme.caramel)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.caramelSoft, in: .rect(cornerRadius: Theme.Radius.row))
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Tip: \(tip)")
                }
                footer
                    .padding(.top, Theme.Spacing.xs)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }
}

extension PageView where Footer == EmptyView {
    init(page: LessonPage, fill: Color = Theme.accentSoft) {
        self.init(page: page, fill: fill) { EmptyView() }
    }
}
