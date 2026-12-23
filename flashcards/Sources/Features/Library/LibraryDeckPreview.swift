import SwiftData
import SwiftUI

/// A starter deck before adding it: tap through the cards, read what it covers, add it.
struct LibraryDeckPreview: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(Speaker.self) private var speaker
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let deck: StarterDeck
    let isAdded: Bool
    let onAdded: (Deck) -> Void
    @State private var index = 0
    @State private var showsBack = false

    private var card: CSVRow { deck.cards[index] }
    private var locked: Bool { deck.isPro && !model.entitled }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    HStack(spacing: Theme.Spacing.md) {
                        DeckIcon(emoji: deck.emoji, art: deck.art, size: 72)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(deck.title).font(Theme.Typeface.title).foregroundStyle(Theme.ink)
                            Text("\(deck.cards.count) cards · \(deck.category.rawValue)")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }

                    VStack(spacing: Theme.Spacing.xs) {
                        HStack {
                            Text("Card \(index + 1)/\(deck.cards.count)")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.secondary)
                                .contentTransition(.numericText())
                            Spacer()
                            Button {
                                speaker.speak(showsBack ? card.back : card.front,
                                              language: showsBack ? deck.backLanguage : deck.frontLanguage)
                            } label: {
                                Label("Listen", systemImage: "speaker.wave.2.fill")
                                    .labelStyle(.iconOnly)
                                    .foregroundStyle(Theme.accent)
                                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                                    .contentShape(.rect)
                            }
                        }
                        Button(action: advance) {
                            ZStack {
                            FlipCard(flipped: showsBack) {
                                FlashcardFace(text: card.front, caption: "Front", minHeight: 220)
                            } back: {
                                FlashcardFace(text: card.back, caption: "Back", minHeight: 220)
                            }
                            .id(index)
                            .transition(Motion.cardAdvance(reduceMotion: reduceMotion))
                            }
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityHint("Shows the other side, then the next card")
                        Text("Tap the card to flip it, then again for the next one.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        SectionLabel(text: "About")
                        Text(deck.about).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        SectionLabel(text: "Cards in deck")
                        ForEach(deck.cards, id: \.self) { row in
                            HStack {
                                Text(row.front).font(Theme.Typeface.callout.weight(.semibold)).foregroundStyle(Theme.ink)
                                Spacer()
                                Text(row.back).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
                                    .multilineTextAlignment(.trailing)
                            }
                            .padding(.vertical, Theme.Spacing.xs)
                            Divider()
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
                .padding(.bottom, 80)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: isAdded ? "Already in your decks" : (locked ? "Unlock with Premium" : "Add deck"),
                              isEnabled: !isAdded, action: add)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
            }
            .animation(Motion.flip, value: index)
            .haptic(.selection, trigger: showsBack)
        }
    }

    private func advance() {
        if showsBack {
            var instant = Transaction()
            instant.disablesAnimations = true
            withTransaction(instant) { showsBack = false }
            index = (index + 1) % deck.cards.count
        } else {
            showsBack = true
        }
    }

    private func add() {
        if locked {
            router.showsPaywall = true
            return
        }
        guard model.entitled || context.liveDeckCount() < ProLimits.freeDecks else {
            router.showsPaywall = true
            return
        }
        let added = deck.install(in: context, sortIndex: context.nextDeckIndex())
        dismiss()
        onAdded(added)
    }
}
