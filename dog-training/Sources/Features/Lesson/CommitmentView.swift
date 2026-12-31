import SwiftUI

/// "Dog parent commitment": five short promises. Each "I do" presses a paw print into the row, and after
/// the fifth the training passport is issued.
struct CommitmentView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 is the intro, 1 to 5 the promises, 6 the end.
    @State private var page = 0
    @State private var pledges = 0
    @State private var isPressing = false
    @State private var gate = TurnGate()

    private let cards = CommitmentConfig.pledges

    private var isOver: Bool { page > cards.count }
    private var pledge: LessonPage? { page > 0 && !isOver ? cards[page - 1] : nil }
    private var pose: MascotPose { isOver ? .trophy : pledge?.pose ?? .reading }

    var body: some View {
        ReaderLayout(scene: .home, place: 0.18 + 0.1 * Double(page), pose: pose, page: page, isBig: isOver) {
            HStack {
                ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() }
                Spacer()
            }
        } prop: {
            if isOver { ConfettiView() }
        } words: {
            if isOver {
                ReaderWords(title: "Welcome to the pack!",
                            text: "\(model.dog.name)'s training passport is issued. Every course you finish adds a stamp.", centered: true) { EmptyView() }
            } else if let pledge {
                ReaderWords(kicker: "I promise to", title: pledge.title, text: pledge.text) { EmptyView() }
            } else {
                ReaderWords(title: "Dog parent commitment",
                            text: "Five short promises to \(model.dog.name). Say \"I do\" to each, and the training passport is yours.") { EmptyView() }
            }
        } foot: {
            if page > 0 {
                PawRow(count: cards.count, pressed: pledges)
                    .padding(.bottom, Theme.Spacing.sm)
                    .transition(.identity)
            }
            PrimaryButton(title: isOver ? "See the passport" : page == 0 ? "Start" : "I do", symbol: page == cards.count ? "heart.fill" : nil,
                          action: next)
                .disabled(isPressing)
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: pledges)
        .sensoryFeedback(.success, trigger: isOver)
    }

    private func next() {
        guard gate.opens() else { return }
        if isOver {
            dismiss()
            // The profile opens once this cover is gone: two covers cannot change places at once.
            Task {
                try? await Task.sleep(for: .seconds(0.55))
                model.showsPassport = true
                model.showsProfile = true
            }
            return
        }
        guard page > 0 else {
            turn()
            return
        }
        isPressing = true
        pledges = page
        Task {
            // The paw print is seen before the page moves on.
            try? await Task.sleep(for: .seconds(0.55))
            if page == cards.count, model.passportIssued == nil { model.passportIssued = .now }
            turn()
            isPressing = false
        }
    }

    private func turn() {
        withAnimation(Motion.reduced(Motion.stage, reduceMotion: reduceMotion)) { page += 1 }
    }
}

/// Five places for a paw print. A new one comes down on its place and leaves its colour there.
private struct PawRow: View {
    let count: Int
    let pressed: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ForEach(1...count, id: \.self) { place in
                PawPlace(isPressed: place <= pressed)
                    .rotationEffect(.degrees(place.isMultiple(of: 2) ? 9 : -9))
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel("Promises")
        .accessibilityValue("\(pressed) of \(count)")
    }
}

private struct PawPlace: View {
    let isPressed: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Image(systemName: "pawprint.fill").foregroundStyle(Theme.track)
            if isPressed {
                Image(systemName: "pawprint.fill")
                    .foregroundStyle(Theme.accent)
                    .transition(reduceMotion ? AnyTransition.opacity : AnyTransition(Stamped()))
            }
        }
        .font(.title2)
        .animation(Motion.stamp, value: isPressed)
    }
}
