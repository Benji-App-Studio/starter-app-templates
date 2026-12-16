import SwiftUI

/// Coach. Without a subscription it sells the personalized program in three paged cards; with one,
/// it opens the program itself.
struct CoachView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var page: Int? = 0
    @State private var showsUpsell = false

    private let cards = [
        ("spot-notebook", "A personal coaching experience, every day", Theme.peach),
        ("spot-carrot-rice", "Easy recipes picked for your goal and taste", Theme.blush),
        ("berry-thumbs", "Bite-size lessons on hunger, habits and cravings", Theme.mint),
    ]

    var body: some View {
        if model.entitled {
            ProgramPage(answers: model.answers)
        } else {
            upsell
        }
    }

    /// The whole page takes each card's tint as it turns, with the title and offer badge fixed above.
    private var upsell: some View {
        let offerOn = model.offerRemaining() != nil
        let tint = cards[min(page ?? 0, cards.count - 1)].2
        return VStack(spacing: Theme.Spacing.lg) {
            VStack(spacing: Theme.Spacing.md) {
                Text("Unlock your personalized program")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                if offerOn {
                    Text("\(OfferMath.discountPercent(store: store))% discount")
                        .font(Theme.Typeface.bodyBold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.fat, in: .rect(cornerRadius: Theme.Radius.chip))
                }
            }
            .padding(.top, Theme.Spacing.xxl)
            .padding(.horizontal, Theme.Spacing.gutter)
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(cards.indices, id: \.self) { index in
                        CoachCard(art: cards[index].0, detail: cards[index].1)
                            .containerRelativeFrame(.horizontal)
                            .id(index)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            PageDots(count: cards.count, current: page ?? 0)
            Button(offerOn ? "Unlock my offer" : "Unlock my program") { showsUpsell = true }
                .buttonStyle(.primary)
                .frame(maxWidth: 260)
                .padding(.bottom, Theme.Spacing.lg)
        }
        .background(tint.ignoresSafeArea())
        .animation(Motion.screen, value: page)
        .sheet(isPresented: $showsUpsell) { UpsellSheet() }
    }
}
