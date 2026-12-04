import SwiftUI

/// "Setting everything up": three bars fill one after another, each with its percentage, then the
/// plan page opens by itself. The bars show time, so they fill linearly even under Reduce Motion.
struct LoaderStep: View {
    let onDone: () -> Void
    @State private var start = Date.now
    @State private var barsDone = 0

    var body: some View {
        let bars = OnboardingConfig.loaderBars
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Text(OnboardingConfig.loaderTitle)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                TimelineView(.animation) { context in
                    let elapsed = context.date.timeIntervalSince(start)
                    VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                        ForEach(Array(bars.enumerated()), id: \.offset) { index, title in
                            let value = min(max((elapsed - Double(index) * Motion.loaderBar) / Motion.loaderBar, 0), 1)
                            bar(title, value: value)
                        }
                    }
                }
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    Mascot(pose: .think, size: Theme.Size.mascotSmall, breathes: true)
                    Text(OnboardingConfig.loaderFootnote)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .padding(.top, Theme.Spacing.lg)
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .sensoryFeedback(trigger: barsDone) { _, count in
            count == bars.count ? .success : .impact(weight: .light)
        }
        .task {
            start = .now
            do {
                for _ in bars {
                    try await Task.sleep(for: .seconds(Motion.loaderBar))
                    barsDone += 1
                }
                try await Task.sleep(for: Motion.commitSettle)
            } catch {
                return
            }
            onDone()
        }
    }

    private func bar(_ title: String, value: Double) -> some View {
        let done = value >= 1
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Text(title)
                Spacer()
                Text(value, format: .percent.precision(.fractionLength(0)))
                    .monospacedDigit()
            }
            .font(Theme.Typeface.label)
            .foregroundStyle(done ? Theme.select : value > 0 ? Theme.accent : Theme.muted)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule()
                        .fill(done ? Theme.select : Theme.accent)
                        .frame(width: proxy.size.width * value)
                }
            }
            .frame(height: Theme.Size.progressBar)
        }
        .accessibilityElement(children: .combine)
    }
}
