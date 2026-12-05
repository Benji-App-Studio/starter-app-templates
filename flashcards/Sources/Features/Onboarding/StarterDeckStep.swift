import SwiftData
import SwiftUI

/// Pick free starter decks; the ones ticked are added before the app opens.
struct StarterDeckStep: View {
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    let next: () -> Void
    @State private var picked: Set<String> = []

    private var options: [StarterDeck] { StarterDecks.all.filter { !$0.isPro } }

    var body: some View {
        OnboardingPage(title: "Start with a ready-made deck", message: "Free decks we wrote. Add as many as you like.") {
            EmptyView()
        } content: {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(options) { deck in
                    let isOn = picked.contains(deck.id)
                    Button {
                        if isOn { picked.remove(deck.id) } else { picked.insert(deck.id) }
                    } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            DeckIcon(emoji: deck.emoji, art: deck.art, size: 52)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(deck.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                                Text("\(deck.cards.count) cards · \(deck.cards[0].front) → \(deck.cards[0].back)")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: isOn ? "checkmark.square.fill" : "square")
                                .font(.title2)
                                .foregroundStyle(isOn ? Theme.accent : Theme.muted)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .padding(Theme.Spacing.sm)
                        .background(isOn ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(isOn ? Theme.accent : Theme.hairline, lineWidth: isOn ? 2 : 1)
                        }
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .animation(Motion.quick, value: picked)
            .haptic(.selection, trigger: picked)
        } footer: {
            PrimaryButton(title: picked.isEmpty ? "Skip for now" : (picked.count == 1 ? "Add 1 deck" : "Add \(picked.count) decks")) {
                for deck in options where picked.contains(deck.id) {
                    deck.install(in: context, sortIndex: context.nextDeckIndex())
                }
                next()
            }
        }
        .onAppear {
            if let language = model.answer("language"), options.contains(where: { $0.id == language }) {
                picked = [language]
            } else if model.answer("goal") == "exam" {
                picked = ["body"]
            }
        }
    }
}
