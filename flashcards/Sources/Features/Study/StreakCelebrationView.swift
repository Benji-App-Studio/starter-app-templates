import SwiftUI

/// Shown after the first session of the day.
struct StreakCelebrationView: View {
    let onContinue: () -> Void
    private let streak: Streak
    @State private var shareImage: Image?
    @State private var shown = false
    @State private var counted = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(dates: [Date], onContinue: @escaping () -> Void) {
        streak = Streak(dates: dates)
        self.onContinue = onContinue
    }

    private var days: Int { max(1, streak.current()) }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            ZStack {
                if shown {
                    Image("art-flame")
                        .resizable()
                        .scaledToFit()
                        .transition(Motion.pop(reduceMotion: reduceMotion))
                }
            }
            .frame(width: 160, height: 160)
            .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xxs) {
                Text("\(counted)")
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text("Day streak")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.peach)
            }
            .accessibilityElement(children: .combine)
            WeekRow(streak: streak, revealed: shown)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            Text(days == 1 ? "Day one. Come back tomorrow and the cards you learned today will be waiting."
                           : "Studying a little every day is what makes spaced repetition work.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            VStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: "Continue", action: onContinue)
                if let shareImage {
                    ShareLink(item: shareImage, preview: SharePreview("My \(days) day streak", image: shareImage)) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                    }
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .haptic(.success, trigger: shown) { _, new in new }
        .task {
            withAnimation(Motion.flip) { shown = true }
            withAnimation(Motion.fill.delay(reduceMotion ? 0 : 0.15)) { counted = days }
            let renderer = ImageRenderer(content: StreakShareCard(days: days))
            renderer.scale = 2
            if let image = renderer.uiImage { shareImage = Image(uiImage: image) }
        }
    }
}
