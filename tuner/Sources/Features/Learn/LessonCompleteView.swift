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
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var drawn = false

    private var perfectRate: Int { playSteps == 0 ? 100 : Int((Double(heard) / Double(playSteps) * 100).rounded()) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                ZStack {
                    Circle()
                        .stroke(Theme.track, lineWidth: Theme.Stroke.ring)
                    // The ring celebrates the finished run, so it always closes; the stars and the
                    // Perfect tile carry how much the tuner actually heard.
                    Circle()
                        .trim(from: 0, to: drawn ? 1 : 0)
                        .stroke(Theme.success, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .neonGlow(Theme.success)
                    Image("ArtTrophy")
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Size.badge * 0.38)
                        .scaleEffect(drawn ? 1 : 0.85)
                        .opacity(drawn ? 1 : 0)
                }
                .frame(width: Theme.Size.badge * 1.6, height: Theme.Size.badge * 1.6)
                .padding(.top, Theme.Spacing.section)
                .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("Lesson completed!")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.success)
                    Text("Lesson \(lessonNumber)")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    StarsRow(earned: drawn ? stars : 0, size: Theme.Typeface.title)
                        .accessibilityIdentifier("lesson-stars")
                }
                // Side by side normally; stacked at accessibility sizes so the numbers stay whole.
                let statsLayout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
                    : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                statsLayout {
                    stat("100%", "Success rate", symbol: "checkmark.circle", color: Theme.success)
                    stat("\(perfectRate)%", "Perfect rate", symbol: "scope", color: Theme.gold)
                    stat("\(maxStreak)", "Max streak", symbol: "flame.fill", color: Theme.ember)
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
        .background {
            Sunburst(color: Theme.success.opacity(0.45))
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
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
            .background {
                // Fades the sunburst out above the buttons instead of cutting it off.
                VStack(spacing: 0) {
                    LinearGradient(colors: [Theme.background.opacity(0), Theme.background],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Spacing.section)
                    Theme.background
                }
                .padding(.top, -Theme.Spacing.section)
                .ignoresSafeArea()
            }
        }
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { drawn = true }
        }
        .sensoryFeedback(.success, trigger: drawn)
    }

    private func stat(_ value: String, _ label: String, symbol: String, color: Color) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            HStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: symbol)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(color)
                Text(value)
                    .font(Theme.Typeface.stat)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.row).stroke(Theme.hairline, lineWidth: Theme.Stroke.hairline))
        .accessibilityElement(children: .combine)
    }
}
