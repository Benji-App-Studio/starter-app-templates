import SwiftUI

/// Shown after the first session of the day: calendar leaves are torn off up to today, then the flame
/// is lit.
struct StreakCelebrationView: View {
    let onContinue: () -> Void
    private let streak: Streak
    private let days: Int
    private let leaves: [Date]
    @State private var shareImage: Image?
    @State private var torn = 0
    @State private var isLit = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(dates: [Date], onContinue: @escaping () -> Void) {
        streak = Streak(dates: dates)
        days = max(1, streak.current())
        // Yesterday's leaf always goes; a longer streak tears off up to four.
        let count = min(4, max(1, days - 1))
        leaves = (0...count).reversed().compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: .now) }
        self.onContinue = onContinue
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                TearOffCalendar(days: leaves, torn: torn)
                    .overlay(alignment: .bottomTrailing) {
                        Image("art-flame")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 104, height: 104)
                            .mask(alignment: .bottom) { Rectangle().frame(height: isLit ? 104 : 0) }
                            .offset(x: 40, y: 34)
                            .accessibilityHidden(true)
                    }
                    .padding(.top, Theme.Spacing.xl)
                    .zIndex(1)
                VStack(spacing: 0) {
                    Text("\(days - (leaves.count - 1 - torn))")
                        .font(.system(size: 88, weight: .black).width(.condensed))
                        .contentTransition(.numericText())
                        .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: torn)
                    Text("day streak")
                        .font(Theme.Typeface.title)
                }
                .foregroundStyle(.white)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(days) day streak")
                WeekRow(streak: streak, revealed: isLit)
                    .padding(Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                Text(days == 1 ? "Day one. Come back tomorrow and the cards you learned today will be waiting."
                               : "A little every day is what makes the words stay.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
            }
            .padding(Theme.Spacing.gutter)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) { buttons }
        .haptic(.impact(weight: .light), trigger: torn)
        .haptic(.success, trigger: isLit)
        .task { await play() }
    }

    private var buttons: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PrimaryButton(title: "Continue", look: .paper, action: onContinue)
            ZStack {
                if let shareImage {
                    ShareLink(item: shareImage, preview: SharePreview("My \(days) day streak", image: shareImage)) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .frame(minHeight: Theme.Size.tap)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.streak)
    }

    private func play() async {
        let renderer = ImageRenderer(content: StreakShareCard(days: days))
        renderer.scale = 2
        if let image = renderer.uiImage { shareImage = Image(uiImage: image) }
        guard !reduceMotion else {
            (torn, isLit) = (leaves.count - 1, true)
            return
        }
        try? await Task.sleep(for: Motion.beforeMoment)
        while torn < leaves.count - 1 {
            torn += 1
            try? await Task.sleep(for: Motion.betweenLeaves)
        }
        withAnimation(Motion.light) { isLit = true }
    }
}
