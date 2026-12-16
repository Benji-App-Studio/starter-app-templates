import StoreKit
import SwiftData
import SwiftUI

struct StudyView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.requestReview) private var requestReview
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(Speaker.self) private var speaker
    @Query private var reviews: [ReviewLog]
    @State private var session: StudySession
    @State private var phase: StudyPhase = .studying
    @State private var typing = false
    @State private var typed = ""
    @State private var editing: Card?
    @State private var moving: Card?
    @State private var gradedCount = 0
    @State private var lastGrade: Grade = .gotIt
    @State private var toast: ToastMessage?

    init(deck: Deck, cards: [Card]) {
        _session = State(initialValue: StudySession(deck: deck, cards: cards))
    }

    private var deck: Deck { session.deck }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            switch phase {
            case .studying:
                studying.transition(.opacity)
            case .complete:
                SessionCompleteView(learned: session.learned.count,
                                    remaining: deck.cards.count - deck.count(.mastered),
                                    canContinue: !deck.cardsForToday().isEmpty,
                                    onContinue: continueStudying,
                                    onDone: finish)
                    .transition(.opacity)
            case .streak:
                StreakCelebrationView(dates: reviews.map(\.date), onContinue: { dismiss() })
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: phase)
        .sheet(item: $editing) { EditCardView(card: $0, deck: deck) }
        .sheet(item: $moving, onDismiss: dropMovedCard) { MoveCardSheet(card: $0, from: deck) }
        .toast($toast)
        .haptic(.impact(weight: .light), trigger: session.revealed) { _, new in new }
        .haptic(.success, trigger: gradedCount) { _, _ in lastGrade == .gotIt }
        .haptic(.warning, trigger: gradedCount) { _, _ in lastGrade == .notQuite }
        .haptic(.success, trigger: phase) { _, new in new == .complete }
        .onDisappear { speaker.stop() }
    }

    private var studying: some View {
        VStack(spacing: 0) {
            topBar
                .padding(.horizontal, Theme.Spacing.xs)
            progressLine
            if let card = session.current {
                GeometryReader { proxy in
                    ScrollView {
                        VStack(spacing: Theme.Spacing.sm) {
                            ZStack {
                                Button { reveal() } label: {
                                    StudyCard(card: card, appearance: CardAppearance(deck: deck),
                                              revealed: session.revealed) { speak(card) }
                                }
                                .buttonStyle(.plain)
                                .allowsHitTesting(!session.revealed)
                                .id(card.id)
                                .transition(Motion.cardAdvance(reduceMotion: reduceMotion))
                            }
                            .frame(minHeight: typing ? 240 : proxy.size.height - Theme.Spacing.md)
                            .accessibilityHint(session.revealed ? "" : "Shows the answer")
                            if typing {
                                TypeAnswerField(text: $typed, answer: card.back, revealed: session.revealed, onCheck: reveal)
                            }
                        }
                        .padding(.vertical, Theme.Spacing.xs)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollDismissesKeyboard(.interactively)
                }
                .padding(.horizontal, Theme.Spacing.sm)
                .animation(Motion.step, value: session.revealed)
                .animation(Motion.flip, value: session.current?.id)
                bottomBar
                    .padding(.horizontal, Theme.Spacing.sm)
            }
        }
        .padding(.bottom, Theme.Spacing.xs)
        .task(id: session.current?.id) {
            if deck.autoplay, let card = session.current { speaker.speak(card.front, language: deck.frontLanguage) }
        }
    }

    /// Edge to edge under the top bar, green as cards are learned.
    private var progressLine: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rectangle().fill(Theme.success.opacity(0.18))
                Rectangle().fill(Theme.success).frame(width: proxy.size.width * session.progress)
            }
        }
        .frame(height: 3)
        .animation(Motion.fill, value: session.progress)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue(Text(session.progress, format: .percent.precision(.fractionLength(0))))
    }

    private var topBar: some View {
        HStack {
            Button { endEarly() } label: {
                Label("End session", systemImage: "xmark")
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.medium))
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            Spacer()
            Text("\(Text("\(session.learned.count)").foregroundStyle(Theme.ink))\(Text("/\(session.total)").foregroundStyle(Theme.muted))")
                .font(Theme.Typeface.callout.weight(.medium))
                .monospacedDigit()
                .contentTransition(.numericText())
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.field, in: .capsule)
                .accessibilityLabel("\(session.learned.count) of \(session.total) cards done")
            Spacer()
            Menu {
                if let card = session.current {
                    Button("Edit card", systemImage: "pencil") { editing = card }
                    Button("Move card", systemImage: "arrowshape.turn.up.right") { moving = card }
                    Button("Freeze card", systemImage: "pause") { freeze(card) }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .rotationEffect(.degrees(90))
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Card options")
        }
        .foregroundStyle(Theme.ink)
    }

    private var bottomBar: some View {
        Group {
            if session.revealed {
                GradeBar(notQuiteCount: session.notQuite, gotItCount: session.gotIt,
                         notQuiteGap: session.preview(.notQuite), gotItGap: session.preview(.gotIt),
                         onGrade: grade)
                    .transition(.opacity)
            } else {
                HStack {
                    Button {
                        typing.toggle()
                        typed = ""
                    } label: {
                        Label(typing ? "Stop typing" : "Type the answer", systemImage: typing ? "keyboard.chevron.compact.down" : "keyboard")
                            .labelStyle(.iconOnly)
                            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                    Button { reveal() } label: {
                        Text("Tap to show answer")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    Button { session.undo(in: context) } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                            .labelStyle(.iconOnly)
                            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                        .disabled(!session.canUndo)
                }
                .font(.title3)
                .foregroundStyle(Theme.secondary)
                .padding(.horizontal, Theme.Spacing.xs)
                .transition(.opacity)
            }
        }
        .frame(minHeight: 72)
        .animation(Motion.step, value: session.revealed)
        .haptic(.selection, trigger: typing)
    }

    private func reveal() {
        guard !session.revealed, let card = session.current else { return }
        session.revealed = true
        if deck.autoplay { speaker.speak(card.back, language: deck.backLanguage) }
    }

    private func speak(_ card: Card) {
        if session.revealed && deck.speakWholeCard {
            speaker.speak("\(card.front). \(card.back)", language: deck.frontLanguage)
        } else if session.revealed {
            speaker.speak(card.back, language: deck.backLanguage)
        } else {
            speaker.speak(card.front, language: deck.frontLanguage)
        }
    }

    private func grade(_ grade: Grade) {
        lastGrade = grade
        gradedCount += 1
        session.answer(grade, in: context)
        typed = ""
        if session.isFinished { complete() }
    }

    private func freeze(_ card: Card) {
        card.isFrozen = true
        session.remove(card)
        toast = ToastMessage(text: "Card frozen", symbol: "snowflake")
        if session.isFinished { complete() }
    }

    private func dropMovedCard() {
        guard let card = session.current, card.deck != deck else { return }
        session.remove(card)
        if session.isFinished { complete() }
    }

    private func complete() {
        model.sessionsCompleted += 1
        if model.sessionsCompleted == 3 { requestReview() }
        phase = .complete
    }

    private func endEarly() {
        if session.learned.isEmpty { dismiss() } else { complete() }
    }

    private func continueStudying() {
        let next = deck.cardsForToday()
        guard !next.isEmpty else { return finish() }
        session = StudySession(deck: deck, cards: deck.shuffle ? next.shuffled() : next)
        phase = .studying
    }

    private func finish() {
        let today = Calendar.current.startOfDay(for: .now)
        let reviewedToday = reviews.contains { Calendar.current.isDateInToday($0.date) }
        if reviewedToday && model.lastCelebration != today {
            model.lastCelebration = today
            phase = .streak
        } else {
            dismiss()
        }
    }
}
