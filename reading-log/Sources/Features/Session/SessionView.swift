import SwiftData
import SwiftUI

/// The reading-session timer, full screen: the page the reader is on (tap to change where the
/// session starts), the clock, four ways to jot something down, a countdown, and Pause and Stop.
/// Stop asks for the page reached, saves the session and moves on to the wrap-up.
struct SessionView: View {
    let book: Book
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sheet: SessionSheet?
    @State private var outcome: SessionOutcome?
    @State private var countdownDone = false
    @State private var confirmsDiscard = false

    private var session: ActiveSession {
        model.activeSession ?? ActiveSession(bookTitle: book.title, bookAddedAt: book.addedAt, startPage: book.currentPage)
    }

    var body: some View {
        ZStack {
            if let outcome {
                WrapUpFlow(outcome: outcome) { dismiss() }
                    .transition(.opacity)
            } else {
                timer
                    .transition(.opacity)
            }
        }
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: outcome?.id)
        .dynamicTypeSize(...Theme.typeLimit)
        .onAppear {
            if model.activeSession == nil, outcome == nil {
                model.activeSession = session
                model.activeSession?.resume()
            }
        }
    }

    private var timer: some View {
        VStack(spacing: 0) {
            HStack {
                IconButton(systemImage: "chevron.down", label: "Hide the timer", filled: false) { dismiss() }
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.sm)

            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("You are reading")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Button {
                            sheet = .startPage
                        } label: {
                            HStack(spacing: Theme.Spacing.xxs) {
                                Text("\(session.startPage)/\(book.pageCount)")
                                    .font(Theme.Typeface.headline)
                                    .monospacedDigit()
                                    .contentTransition(.numericText())
                                Image(systemName: "chevron.down").font(.caption.weight(.bold))
                            }
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .background(Theme.accentSoft, in: .capsule)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Starting page \(session.startPage) of \(book.pageCount)")
                        .accessibilityHint("Changes the page this session starts from")
                        BookCover(book: book, width: Theme.Size.gridCoverWidth)
                            .padding(.top, Theme.Spacing.xs)
                        Text(book.title)
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                        Text("by \(book.author)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }

                    SessionClock(session: session)

                    Grid(horizontalSpacing: Theme.Spacing.xs, verticalSpacing: Theme.Spacing.xs) {
                        // The four buttons share two columns; their labels stop growing first.
                        GridRow {
                            jot("Add Quote", symbol: NoteKind.quote.symbol) { sheet = .note(.quote) }
                            jot("Add Character", symbol: "person.badge.plus") { sheet = .character }
                        }
                        GridRow {
                            jot("Add Thought", symbol: NoteKind.thought.symbol) { sheet = .note(.thought) }
                            jot("Add Word", symbol: NoteKind.word.symbol) { sheet = .note(.word) }
                        }
                    }
                    .dynamicTypeSize(...Theme.denseTypeLimit)

                    CountdownRow(session: session, isDone: countdownDone) { sheet = .countdown }

                    if !model.entitled {
                        Button {
                            model.presentedPaywall = nil
                            sheet = .plans
                        } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                Image(systemName: "heart.fill").foregroundStyle(Theme.gold)
                                Text("Keep every book you read with \(AppConfig.name) PRO.")
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: Theme.Spacing.xs)
                                Text("Get Pro")
                                    .font(Theme.Typeface.label)
                                    .foregroundStyle(Theme.onGold)
                                    .padding(.horizontal, Theme.Spacing.sm)
                                    .padding(.vertical, Theme.Spacing.xs)
                                    .background(Theme.gold, in: .capsule)
                            }
                            .padding(Theme.Spacing.sm)
                            .background(Theme.goldSoft, in: .rect(cornerRadius: Theme.Radius.row))
                            .contentShape(.rect(cornerRadius: Theme.Radius.row))
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                SecondaryButton(
                    title: session.isRunning ? "PAUSE" : "RESUME",
                    systemImage: session.isRunning ? "pause.fill" : "play.fill",
                    action: toggle
                )
                PrimaryButton(title: "STOP", systemImage: "stop.fill", fill: Theme.danger, ink: Theme.onDanger) {
                    pause()
                    sheet = .end
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.background)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(alignment: .top) { CoverGlow(book: book) }
        .background(Theme.background.ignoresSafeArea())
        .overlay {
            if !model.timerTipSeen {
                TimerTip { model.timerTipSeen = true }
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: model.timerTipSeen)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .startPage:
                PageEntrySheet(
                    title: "Current page",
                    message: "Change the page from which this reading session should begin!",
                    button: "Change", initial: session.startPage, limit: book.pageCount
                ) { page in
                    model.activeSession?.startPage = page
                }
            case .end:
                EndSessionSheet(book: book, startPage: session.startPage, onSave: save, onDiscard: { confirmsDiscard = true })
            case let .note(kind):
                NoteSheet(book: book, kind: kind, page: session.startPage)
            case .character:
                CharacterSheet(book: book)
            case .countdown:
                CountdownSheet { seconds in setCountdown(seconds) }
            case .plans:
                PlansView { self.sheet = nil }
            }
        }
        .alert("Don't save this session?", isPresented: $confirmsDiscard) {
            Button("Cancel", role: .cancel) {}
            Button("Discard session", role: .destructive, action: discard)
        } message: {
            Text("The time on the clock is thrown away. Notes you added stay with the book.")
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: session.isRunning)
        .sensoryFeedback(.success, trigger: countdownDone) { _, new in new }
        .task(id: session.countdown) { await watchCountdown() }
        .onChange(of: model.entitled) { _, entitled in
            if entitled, case .plans = sheet { sheet = nil }
        }
    }

    private func jot(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.primaryButton - Theme.Spacing.xs)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
    }

    private func toggle() {
        if session.isRunning {
            pause()
        } else {
            model.activeSession?.resume()
            scheduleCountdownAlert()
        }
    }

    private func pause() {
        model.activeSession?.pause()
        Reminders.cancelCountdown()
    }

    private func setCountdown(_ seconds: TimeInterval?) {
        // The countdown runs from now, on top of what is already on the clock. The target is
        // worked out first: reading the session while writing to it is an exclusivity violation.
        let target = seconds.map { session.elapsed() + $0 }
        model.activeSession?.countdown = target
        countdownDone = false
        scheduleCountdownAlert()
    }

    private func scheduleCountdownAlert() {
        guard let remaining = model.activeSession?.remaining(), model.activeSession?.isRunning == true, remaining > 0 else {
            Reminders.cancelCountdown()
            return
        }
        Task { await Reminders.scheduleCountdown(after: remaining, bookTitle: book.title) }
    }

    private func watchCountdown() async {
        while !Task.isCancelled {
            if let remaining = model.activeSession?.remaining(), remaining <= 0, !countdownDone {
                countdownDone = true
                model.activeSession?.pause()
            }
            try? await Task.sleep(for: .seconds(1))
        }
    }

    private func save(endPage: Int) {
        let seconds = Int(session.elapsed())
        let start = session.startPage
        model.activeSession = nil
        Reminders.cancelCountdown()
        outcome = SessionActions.log(book: book, seconds: seconds, startPage: start, endPage: endPage, context: context, model: model)
    }

    private func discard() {
        model.activeSession = nil
        Reminders.cancelCountdown()
        dismiss()
    }
}
