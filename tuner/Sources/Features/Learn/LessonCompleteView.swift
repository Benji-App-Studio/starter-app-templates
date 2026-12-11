import SwiftUI

/// "Lesson completed!": the badge with stars, then success rate, perfect rate (notes the tuner
/// heard) and the longest run heard in a row. Continue or Retry.
struct LessonCompleteView: View {
    let lessonNumber: Int
    let stars: Int
    let playSteps: Int
    let heard: Int
    let maxStreak: Int
    let onContinue: () -> Void
    let onRetry: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    private var perfectRate: Int { playSteps == 0 ? 100 : Int((Double(heard) / Double(playSteps) * 100).rounded()) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                ZStack {
                    Circle()
                        .stroke(Theme.track, lineWidth: Theme.Stroke.ring)
                    Circle()
                        .trim(from: 0, to: drawn ? CGFloat(perfectRate) / 100 : 0)
                        .stroke(Theme.success, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .neonGlow(Theme.success)
                    Image(systemName: "trophy.fill")
                        .font(.system(size: Theme.Size.badge * 0.5))
                        .foregroundStyle(Theme.gold)
                }
                .frame(width: Theme.Size.badge * 1.6, height: Theme.Size.badge * 1.6)
                .padding(.top, Theme.Spacing.section)
                .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("Lesson \(lessonNumber) completed!")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    StarsRow(earned: drawn ? stars : 0, size: Theme.Typeface.title)
                        .accessibilityIdentifier("lesson-stars")
                }
                HStack(spacing: Theme.Spacing.sm) {
                    stat("100%", "Success rate")
                    stat("\(perfectRate)%", "Perfect rate")
                    stat("\(maxStreak)", "Max streak")
                }
                if heard < playSteps {
                    Text("Perfect counts the notes and chords the tuner heard. Play near your phone to earn all three stars.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Continue", action: onContinue)
                    .accessibilityIdentifier("lesson-continue")
                SecondaryButton(title: "Retry", systemImage: "arrow.counterclockwise", action: onRetry)
                    .accessibilityIdentifier("lesson-retry")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .background(Theme.background)
        }
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { drawn = true }
        }
        .sensoryFeedback(.success, trigger: drawn)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
            Text(label)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
