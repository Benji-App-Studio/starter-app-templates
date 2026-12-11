import SwiftUI

/// The shared layout of a routine page and a course page: hero, a white sheet with About and
/// Benefits and the list, and Start Training pinned at the bottom.
struct DetailPage<Content: View>: View {
    let title: String
    let pill: String
    let art: String
    let tint: Tint
    let about: String
    let benefits: [String]
    let onStart: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                DetailHero(title: title, pill: pill, art: art, tint: tint)
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    if !about.isEmpty { AboutBlock(text: about) }
                    if !benefits.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Benefits").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                            ForEach(benefits, id: \.self) { CheckLine(text: $0) }
                        }
                    }
                    content
                }
                .padding(Theme.Spacing.gutter)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.background, in: .rect(topLeadingRadius: Theme.Radius.card, topTrailingRadius: Theme.Radius.card))
                .offset(y: -Theme.Radius.card)
            }
        }
        .scrollIndicators(.hidden)
        .background {
            VStack(spacing: 0) {
                tint.color
                Theme.background
            }
            .ignoresSafeArea()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Start Training", action: onStart)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }
}
