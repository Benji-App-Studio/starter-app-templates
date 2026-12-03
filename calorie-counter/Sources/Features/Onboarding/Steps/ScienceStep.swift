import SwiftUI

/// "Thank you for sharing your story": four slides behind one loading bar, then the quiz moves on.
struct ScienceStep: View {
    let context: QuizContext
    @State private var slide = 0
    @State private var progress = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let titles = [
        "\(AppConfig.name) is built around how habits really form.",
        "Your plan pairs daily coaching with habit science.",
        "No more yo-yo diets. Get results that last.",
        "Every meal you log makes your plan smarter.",
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text("Thank you")
                Text("for sharing your story.")
            }
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.body)
            Text(titles[slide])
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .frame(minHeight: 110)
                .id(slide)
                .transition(.opacity)
            card
                .id(slide * 10)
                .transition(.opacity)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xs) {
                ProgressView(value: progress)
                    .tint(Theme.ink)
                    .frame(maxWidth: 220)
                Text("Creating your plan")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
            }
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.skyTint.ignoresSafeArea())
        .animation(Motion.screen, value: slide)
        .task {
            for index in titles.indices {
                slide = index
                withAnimation(.linear(duration: 2.2)) { progress = Double(index + 1) / Double(titles.count) }
                try? await Task.sleep(for: .seconds(2.4))
            }
            context.next()
        }
    }

    private var card: some View {
        Group {
            switch slide {
            case 0: Art("berry-think", height: 180).breathing()
            case 1: HabitLoopDiagram()
            case 2: YoYoChart(progress: 1).frame(height: 180)
            default: Art("spot-clipboard", height: 180)
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: 240)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.panel))
    }
}
