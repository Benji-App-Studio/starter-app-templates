import SwiftData
import SwiftUI

/// A library deck before it is added: look through its real cards on a table in the box's color.
struct LibraryDeckPreview: View {
    @Environment(\.pageSize) private var page
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(Speaker.self) private var speaker
    @Query private var decks: [Deck]
    let deck: StarterDeck

    private var added: Deck? { decks.first { $0.libraryID == deck.id && !$0.isArchived } }
    private var locked: Bool { model.isLocked(deck) }

    var body: some View {
        let ink = deck.cover.onTable
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(deck.title)
                        .font(Theme.Typeface.statement)
                        .accessibilityAddTraits(.isHeader)
                    Text(deck.about)
                        .font(Theme.Typeface.callout)
                        .opacity(0.9)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.Spacing.gutter)

                BrowseStack(cards: deck.cards.map { CardContent(front: CardSide(text: $0.front), back: CardSide(text: $0.back)) }) { card, isBack in
                    speaker.speak(isBack ? card.back.text : card.front.text, language: isBack ? deck.backLanguage : deck.frontLanguage)
                }
                .frame(width: min(300, page.width - 80), height: min(380, page.height * 0.46))

                Text("\(deck.cards.count) cards. Tap one to turn it.")
                    .font(Theme.Typeface.callout.weight(.semibold))
            }
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .background(deck.cover.table)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: buttonTitle, look: .paper, action: act)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(deck.cover.table)
        }
        .haptic(.success, trigger: added != nil) { _, new in new }
        .onDisappear { speaker.stop() }
    }

    private var buttonTitle: String {
        if added != nil { return "Open the box" }
        return locked ? "Unlock with Premium" : "Add to my boxes"
    }

    private func act() {
        if let added { return router.open(added) }
        guard !locked else { return router.askForPro(.deck(deck), then: add) }
        add()
    }

    private func add() {
        deck.install(in: context, sortIndex: context.nextDeckIndex())
    }
}
