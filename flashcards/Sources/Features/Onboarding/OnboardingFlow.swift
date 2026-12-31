import Observation
import SwiftData
import SwiftUI

/// Where the person is in the onboarding, and what they made on the way. Nothing is saved to the shelves
/// until the last page, so going back never leaves a deck twice.
@Observable
final class OnboardingFlow {
    private(set) var step = OnboardingStep.welcome
    /// The way the pages move. It is set a frame before they do.
    private(set) var isForward = true
    /// The move is between the welcome page and the first card.
    private(set) var isLeavingWelcome = true
    private(set) var isMoving = false

    var word = OnboardingConfig.exampleWord
    var meaning = OnboardingConfig.exampleMeaning
    var photo: Data?
    var cardIsMade = false
    var pickedDecks: Set<String> = []
    /// A box was picked for them once; after that the choice is theirs.
    var hasSuggested = false
    /// Answers to the habit cards, by question.
    var habits: [String: Bool] = [:]

    private let model: AppModel

    init(model: AppModel) {
        self.model = model
    }

    var steps: [OnboardingStep] { OnboardingStep.flow(goal: model.answer(OnboardingConfig.goalID)) }
    var index: Int { steps.firstIndex(of: step) ?? 0 }
    var progress: Double { Double(index) / Double(max(1, steps.count - 1)) }
    var pagesLeft: Int { steps.count - 1 - index }

    func next() { move(by: 1) }

    func back() {
        // Back on the finished card is back to writing it.
        if step == .firstCard, cardIsMade {
            cardIsMade = false
            return
        }
        guard index > 0 else { return }
        move(by: -1)
    }

    private func move(by offset: Int) {
        guard !isMoving, steps.indices.contains(index + offset) else { return }
        isMoving = true
        isForward = offset > 0
        let target = steps[index + offset]
        isLeavingWelcome = step == .welcome || target == .welcome
        Task {
            try? await Task.sleep(for: Motion.frame)
            withAnimation(Motion.lift) { step = target } completion: { self.isMoving = false }
        }
    }

    /// Free decks, and the deck of the language they chose.
    var offeredDecks: [StarterDeck] { StarterDecks.all.filter { !model.isLocked($0) } }

    var hasExample: Bool { word == OnboardingConfig.exampleWord && meaning == OnboardingConfig.exampleMeaning }

    func putExampleBack() {
        word = OnboardingConfig.exampleWord
        meaning = OnboardingConfig.exampleMeaning
    }

    /// The word card. The example word brings its own picture; any other word has only what was added.
    var firstCard: CardContent {
        let text = word.trimmingCharacters(in: .whitespacesAndNewlines)
        let example = text.caseInsensitiveCompare(OnboardingConfig.exampleWord) == .orderedSame
        let picture = photo ?? (example ? UIImage(named: "art-rainbow")?.jpegData(compressionQuality: 0.85) : nil)
        return CardContent(front: CardSide(text: text),
                           back: CardSide(text: meaning.trimmingCharacters(in: .whitespacesAndNewlines), photo: picture))
    }

    var canMakeCard: Bool {
        !word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !meaning.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var boxCount: Int { pickedDecks.count + (cardIsMade ? 1 : 0) }
    var cardCount: Int {
        StarterDecks.all.filter { pickedDecks.contains($0.id) }.reduce(cardIsMade ? 1 : 0) { $0 + $1.cards.count }
    }

    /// Puts everything on the shelves, set up the way the answers asked for.
    func install(in context: ModelContext) {
        var decks: [Deck] = []
        let answersFirst = model.answer(OnboardingConfig.levelID) == OnboardingConfig.knowsSomeLevel
        for starter in StarterDecks.all where pickedDecks.contains(starter.id) {
            let isStudied = starter.id == model.answer(OnboardingConfig.languageID)
            decks.append(starter.install(in: context, sortIndex: context.nextDeckIndex(), isReversed: isStudied && answersFirst))
        }
        if cardIsMade {
            let deck = Deck(name: OnboardingConfig.firstDeckName, coverID: DeckCover.first.id, sortIndex: context.nextDeckIndex())
            context.insert(deck)
            deck.cards.append(Card(content: firstCard, algorithm: deck.algorithm))
            decks.append(deck)
        }
        for deck in decks {
            deck.speakWholeCard = habits[OnboardingConfig.hearsWords] ?? false
            deck.shuffle = habits[OnboardingConfig.likesSurprise] ?? false
        }
        model.typesAnswers = habits[OnboardingConfig.typesAnswers] ?? false
        try? context.save()
    }
}
