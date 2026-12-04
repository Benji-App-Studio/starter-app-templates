import SwiftUI

/// "Tailoring your program": four lines fill one after another with a running percentage, then
/// onboarding ends. With Reduce Motion the lines step to full without sliding.
struct LoaderStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: [Double] = Array(repeating: 0, count: OnboardingConfig.loaderLines.count)
    @State private var done: Set<Int> = []
    @State private var finished = 0

    private var total: Int {
        Int(progress.reduce(0, +) / Double(progress.count) * 100)
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content.frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .statusBarScrim()
            .scrollIndicators(.hidden)
        }
        .sensoryFeedback(.success, trigger: finished)
        .task { await run() }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.md)
            Mascot(pose: .phone, size: Theme.Size.stepArt)
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityAddTraits(.isHeader)
            Text("\(total)%")
                .font(Theme.Typeface.bigNumber.monospacedDigit())
                .foregroundStyle(Theme.accent)
                .contentTransition(.numericText(value: Double(total)))
            VStack(spacing: Theme.Spacing.md) {
                ForEach(OnboardingConfig.loaderLines.indices, id: \.self) { index in
                    LoaderLine(title: OnboardingConfig.loaderLines[index], progress: progress[index],
                               isDone: done.contains(index))
                }
            }
            .card(padding: Theme.Spacing.lg)
            .padding(.horizontal, Theme.Spacing.gutter)
            VStack(spacing: Theme.Spacing.xxs) {
                Text("“\(ShowcaseConfig.loaderQuote)”")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                Text(ShowcaseConfig.loaderAuthor)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: Theme.Spacing.md)
        }
    }

    private func run() async {
        for index in progress.indices {
            if reduceMotion {
                progress[index] = 1
                try? await Task.sleep(for: .seconds(0.6))
            } else {
                withAnimation(.smooth(duration: Motion.loaderLine)) { progress[index] = 1 }
                try? await Task.sleep(for: .seconds(Motion.loaderLine))
            }
            done.insert(index)
        }
        finished += 1
        try? await Task.sleep(for: .seconds(0.5))
        onNext()
    }
}
