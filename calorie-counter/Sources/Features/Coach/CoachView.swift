import SwiftUI

/// Coach. Without a subscription it sells the personalized program in three paged cards; with one,
/// it opens the program itself.
struct CoachView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var page: Int? = 0
    @State private var showsUpsell = false

    private let cards = [
        ("berry-thumbs", "Weekly coaching", "A plan that adapts each week to how you actually ate.", Theme.peach),
        ("spot-carrot-rice", "Easy recipes", "Quick, balanced recipes picked for your goal and taste.", Theme.blush),
        ("spot-notebook", "Bite-size lessons", "Short reads on hunger, habits and cravings, one a day.", Theme.mint),
    ]

    var body: some View {
        if model.entitled {
            ProgramPage(answers: model.answers)
        } else {
            upsell
        }
    }

    private var upsell: some View {
        let offerOn = model.offerRemaining() != nil
        return VStack(spacing: Theme.Spacing.lg) {
            VStack(spacing: Theme.Spacing.xs) {
                if offerOn {
                    Text("\(OfferMath.discountPercent(store: store))% discount")
                        .font(Theme.Typeface.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.accent, in: .capsule)
                }
                Text("Unlock your personalized program")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, Theme.Spacing.lg)
            .padding(.horizontal, Theme.Spacing.gutter)
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(cards.indices, id: \.self) { index in
                        let card = cards[index]
                        CoachCard(art: card.0, title: card.1, detail: card.2, tint: card.3)
                            .containerRelativeFrame(.horizontal)
                            .id(index)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            PageDots(count: cards.count, current: page ?? 0)
            Button(offerOn ? "Unlock my offer" : "Unlock my program") { showsUpsell = true }
                .buttonStyle(.primary)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .background(Theme.paper.ignoresSafeArea())
        .sheet(isPresented: $showsUpsell) { UpsellSheet() }
    }
}
