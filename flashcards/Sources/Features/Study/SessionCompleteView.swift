import SwiftUI

/// The end of a session: the learned cards drop into their box, a paper band closes it, and the results
/// are dealt out below.
struct SessionCompleteView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Taken when the page opens; the numbers must not change while it is on screen.
    @State private var summary: SessionSummary
    @State private var isPacked = false
    @State private var isBanded = false
    @State private var isDealt = false
    let cover: DeckCover
    let canContinue: Bool
    let onContinue: () -> Void
    let onDone: () -> Void

    init(summary: SessionSummary, cover: DeckCover, canContinue: Bool, onContinue: @escaping () -> Void, onDone: @escaping () -> Void) {
        _summary = State(initialValue: summary)
        self.cover = cover
        self.canContinue = canContinue
        self.onContinue = onContinue
        self.onDone = onDone
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                boxes
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(summary.headline)
                        .font(Theme.Typeface.statement)
                        .accessibilityAddTraits(.isHeader)
                    Text(summary.detail)
                        .font(Theme.Typeface.body)
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(cover.onTable)
                VStack(spacing: Theme.Spacing.sm) {
                    if !summary.returns.isEmpty { returns.modifier(Dealt(isDealt: isDealt, order: 0)) }
                    if !summary.missed.isEmpty { missed.modifier(Dealt(isDealt: isDealt, order: 1)) }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) { buttons }
        .haptic(.impact(weight: .medium), trigger: isBanded)
        .task { await play() }
    }

    private var boxes: some View {
        ZStack {
            ForEach(Array(summary.decks.enumerated().reversed()), id: \.offset) { index, deck in
                PackedBox(cover: deck.cover, title: deck.name, width: 138, isPacked: isPacked, isBanded: isBanded && index == 0)
                    .scaleEffect(index == 0 ? 1 : 0.82, anchor: .bottom)
                    .rotationEffect(.degrees([0, -9, 9][index]), anchor: .bottom)
                    .offset(x: [0, -84, 84][index])
            }
        }
        .padding(.top, Theme.Spacing.section)
    }

    private var returns: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("They come back")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(summary.returns.prefix(4)) { item in
                HStack {
                    Text(item.label)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Text(item.count == 1 ? "1 card" : "\(item.count) cards")
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
                .font(Theme.Typeface.callout)
            }
        }
        .panel()
    }

    private var missed: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Worth another look")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(Array(summary.missed.prefix(5).enumerated()), id: \.offset) { _, card in
                VStack(alignment: .leading, spacing: 0) {
                    Text(card.front.text.isEmpty ? "Picture card" : card.front.text)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    Text(card.back.text)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
            if summary.missed.count > 5 {
                Text("And \(summary.missed.count - 5) more")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .panel()
    }

    private var buttons: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PrimaryButton(title: canContinue ? "Keep going" : "Done", look: .paper, action: canContinue ? onContinue : onDone)
            if canContinue {
                Button(action: onDone) {
                    Text("Done for now")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(cover.onTable)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .background(cover.table)
    }

    private func play() async {
        guard !reduceMotion else {
            (isPacked, isBanded, isDealt) = (true, true, true)
            return
        }
        try? await Task.sleep(for: Motion.frame)
        isPacked = true
        try? await Task.sleep(for: Motion.beforeBand)
        withAnimation(Motion.band) { isBanded = true }
        isDealt = true
    }
}

/// A result panel dealt up from under the buttons.
private struct Dealt: ViewModifier {
    let isDealt: Bool
    let order: Int

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isDealt ? 0 : order == 0 ? 6 : -6))
            .offset(y: isDealt ? 0 : 700)
            .animation(Motion.deal(order), value: isDealt)
    }
}

private extension View {
    func panel() -> some View {
        padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
