import SwiftData
import SwiftUI

/// A study session: a table in the color of the card's deck, the stack of cards, and the learned pile.
/// Then the finish page, and the streak once a day.
struct StudyView: View {
    /// The coordinates the learned pile and the stack share.
    nonisolated static let space = "study"

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(Speaker.self) private var speaker
    @Query private var reviews: [ReviewLog]
    @State private var session: StudySession
    @State private var table = StudyTable()
    @State private var phase: StudyPhase = .studying
    @State private var streakIsNext = false
    @State private var pile = CGPoint.zero
    @State private var showsQuestion = false
    @State private var typed = ""
    @State private var answerGiven = ""
    @State private var editing: Card?
    @State private var moving: Card?
    /// Deleted from the edit sheet; it goes once that sheet has closed.
    @State private var doomed: Card?
    @State private var toast: ToastMessage?
    /// The last cover, so the table keeps its color when the stack is empty.
    @State private var cover: DeckCover

    private let scope: StudyScope

    init(launch: StudyLaunch) {
        _session = State(initialValue: StudySession(cards: launch.cards))
        _cover = State(initialValue: launch.cards.first?.deck?.cover ?? .standard)
        scope = launch.scope
    }

    var body: some View {
        ZStack {
            // Under everything: a page that leaves is put behind its equals, and would be gone at once.
            cover.table.ignoresSafeArea().zIndex(-1)
            switch phase {
            case .studying:
                studying.transition(page)
            case .complete:
                SessionCompleteView(summary: SessionSummary(session: session), cover: cover,
                                    canContinue: !scope.nextCards(in: context, goal: model.dailyGoal).isEmpty,
                                    onContinue: continueStudying, onDone: finish)
                    .transition(PageRise(isReduced: reduceMotion, isCovered: streakIsNext))
            case .streak:
                StreakCelebrationView(dates: reviews.map(\.date)) { dismiss() }
                    .background(Theme.streak, ignoresSafeAreaEdges: .all)
                    .transition(PageRise(isReduced: reduceMotion))
                    .zIndex(1)
            }
        }
        .coordinateSpace(.named(Self.space))
        .animation(Motion.reduced(Motion.table, reduceMotion: reduceMotion), value: cover)
        .animation(Motion.reduced(Motion.rise, reduceMotion: reduceMotion), value: phase)
        .onChange(of: session.current?.deck?.cover) { _, next in
            if let next { cover = next }
        }
        .sheet(item: $editing, onDismiss: deletePending) { card in EditCardView(card: card) { doomed = card } }
        .sheet(item: $moving) { MoveCardSheet(card: $0) }
        .toast($toast)
        .haptic(.impact(weight: .light), trigger: session.revealed) { _, new in new }
        .haptic(.impact(weight: .medium), trigger: table.stamp) { _, new in new != nil }
        .haptic(.success, trigger: session.learned.count) { old, new in new > old }
        .onDisappear { speaker.stop() }
    }

    private var ink: Color { cover.onTable }
    private var canType: Bool { session.current?.content.back.isTypable == true }

    /// The table is cleared at once; the cards that are dealt next bring their own movement.
    private var page: some Transition {
        AsymmetricTransition(insertion: .opacity.animation(Motion.fade.delay(0.12)), removal: .opacity.animation(Motion.fade))
    }

    private var studying: some View {
        VStack(spacing: Theme.Spacing.sm) {
            topBar
            StudyStack(session: session, table: table, pile: pile, showsQuestion: showsQuestion,
                       onTap: tapCard, onSpeak: speak, onThrow: send)
                .padding(.horizontal, Theme.Spacing.xs)
            StudyControls(session: session, ink: ink, isTyping: model.typesAnswers, canType: canType,
                          typed: $typed, answerGiven: answerGiven,
                          onReveal: reveal, onToggleTyping: toggleTyping, onGrade: stampAndSend)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xs)
        .task(id: session.turn) {
            table.isDealt = session.turn > 0
            if let card = session.current, !session.revealed { autoplay(card.front, language: card.deck?.frontLanguage) }
        }
    }

    private var topBar: some View {
        ZStack {
            VStack(spacing: 0) {
                LearnedPile(learned: session.learned.count, total: session.total, ink: ink)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { frame in
                        pile = CGPoint(x: frame.minX + 14, y: frame.midY)
                    }
            }
            HStack(spacing: 0) {
                iconButton("End session", symbol: "xmark", action: endEarly)
                Spacer()
                iconButton("Undo", symbol: "arrow.uturn.backward", action: undo)
                    .disabled(!canUndo)
                    .opacity(canUndo ? 1 : 0.35)
                Menu {
                    if let card = session.current {
                        Button("Edit card", systemImage: "pencil") { editing = card }
                        Button("Move card", systemImage: "arrowshape.turn.up.right") { moving = card }
                        Button("Freeze card", systemImage: "snowflake") { freeze(card) }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 17, weight: .bold))
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Card options")
            }
            .foregroundStyle(ink)
        }
        .padding(.horizontal, -Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.tap)
    }

    private func iconButton(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .labelStyle(.iconOnly)
                .font(.system(size: 17, weight: .bold))
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    private var canUndo: Bool { session.lastGrade != nil && table.stamp == nil }

    // MARK: The card on top

    private func tapCard() {
        if session.revealed { showsQuestion.toggle() } else { reveal() }
    }

    private func reveal() {
        guard !session.revealed, let card = session.current else { return }
        showsQuestion = false
        answerGiven = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        withAnimation(Motion.step) { session.revealed = true }
        autoplay(card.back, language: card.deck?.backLanguage)
    }

    private func toggleTyping() {
        typed = ""
        hideKeyboard()
        withAnimation(Motion.step) { model.typesAnswers.toggle() }
    }

    /// Autoplay is a Pro setting: a deck keeps it when Pro ends, and stays quiet.
    private func autoplay(_ text: String, language: String?) {
        guard let language, session.current?.deck?.autoplay == true, model.entitled else { return }
        speaker.speak(text, language: language)
    }

    private func speak() {
        guard let card = session.current, let deck = card.deck else { return }
        let front = Speaker.Line(text: card.front, language: deck.frontLanguage)
        let back = Speaker.Line(text: card.back, language: deck.backLanguage)
        if !session.revealed || showsQuestion {
            speaker.speak([front])
        } else {
            speaker.speak(deck.speakWholeCard ? [front, back] : [back])
        }
    }

    // MARK: Grades

    /// A grade from a button: the stamp comes down first, then the card goes.
    private func stampAndSend(_ grade: Grade) {
        guard session.revealed, table.stamp == nil else { return }
        guard !reduceMotion else { return send(grade, from: .zero) }
        withAnimation(Motion.stamp) { table.stamp = grade }
        Task {
            try? await Task.sleep(for: Motion.stampHolds)
            send(grade, from: .zero)
        }
    }

    private func send(_ grade: Grade, from start: CGSize) {
        guard let card = session.current else { return }
        withAnimation(Motion.reduced(Motion.moveUp, reduceMotion: reduceMotion)) {
            table.send(card, way: grade == .gotIt ? .pile : .under, isTurned: !showsQuestion, from: start)
            session.answer(grade, in: context)
            showsQuestion = false
        }
        typed = ""
        completeIfEmpty()
    }

    private func undo() {
        guard let grade = session.lastGrade else { return }
        withAnimation(Motion.reduced(Motion.moveUp, reduceMotion: reduceMotion)) {
            table.bringBack(grade)
            session.undo(in: context)
            showsQuestion = false
        }
        answerGiven = ""
        typed = ""
    }

    // MARK: Card options

    private func freeze(_ card: Card) {
        takeOff(card)
        card.isFrozen = true
        toast = ToastMessage(text: "Card frozen", symbol: "snowflake")
    }

    private func deletePending() {
        guard let card = doomed else { return }
        doomed = nil
        takeOff(card)
        context.delete(card)
        toast = ToastMessage(text: "Card deleted", symbol: "trash")
    }

    private func takeOff(_ card: Card) {
        withAnimation(Motion.reduced(Motion.moveUp, reduceMotion: reduceMotion)) {
            table.send(card, way: .away, isTurned: session.revealed && !showsQuestion)
            session.remove(card)
        }
        typed = ""
        completeIfEmpty()
    }

    // MARK: The end

    private func completeIfEmpty() {
        guard session.isFinished else { return }
        guard session.answered > 0 else { return dismiss() }
        Task {
            // The last card reaches the pile first.
            try? await Task.sleep(for: model.typesAnswers ? Motion.beforeFinishTyping : Motion.beforeFinish)
            complete()
        }
    }

    private func complete() {
        guard phase == .studying else { return }
        // A message would lie on the buttons of the finish page.
        toast = nil
        model.sessionsCompleted += 1
        if model.sessionsCompleted == 3 { model.asksForReview = true }
        // The packed box stands on a table of its own color.
        cover = SessionSummary(session: session).decks.first?.cover ?? cover
        phase = .complete
    }

    private func endEarly() {
        guard session.answered > 0 else { return dismiss() }
        guard model.typesAnswers else { return complete() }
        hideKeyboard()
        Task {
            try? await Task.sleep(for: Motion.keyboardSlides)
            complete()
        }
    }

    /// The keyboard slides away on its own; with its field gone it would be cut off.
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func continueStudying() {
        let next = scope.nextCards(in: context, goal: model.dailyGoal)
        guard !next.isEmpty else { return finish() }
        session = StudySession(cards: next)
        cover = next.first?.deck?.cover ?? cover
        table = StudyTable()
        phase = .studying
    }

    private func finish() {
        let today = Calendar.current.startOfDay(for: .now)
        let reviewedToday = reviews.contains { Calendar.current.isDateInToday($0.date) }
        if reviewedToday && model.lastCelebration != today {
            model.lastCelebration = today
            streakIsNext = true
            Task {
                // The finish page learns that it will be covered before it is.
                try? await Task.sleep(for: Motion.frame)
                phase = .streak
            }
        } else {
            dismiss()
        }
    }
}
