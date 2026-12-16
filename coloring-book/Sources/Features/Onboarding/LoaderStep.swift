import SwiftUI

/// The last page: a strip of painted covers, a thank-you, and a short bar that fills while the
/// answers are applied. It moves on by itself.
struct LoaderStep: View {
    let onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress = 0.0
    @State private var line = 0
    @State private var finished = 0

    private let covers = Library.categories.map(\.coverName)

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            VStack(spacing: 0) {
                ForEach(0..<2, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<4, id: \.self) { column in
                            Color.clear
                                .aspectRatio(0.84, contentMode: .fit)
                                .overlay {
                                    Image(decorative: covers[(row * 4 + column) % covers.count])
                                        .resizable()
                                        .scaledToFill()
                                }
                                .clipped()
                        }
                    }
                }
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text(OnboardingConfig.loaderTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Capsule()
                        .fill(Theme.hairline)
                        .frame(height: 6)
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(Theme.accent)
                                .scaleEffect(x: progress, anchor: .leading)
                        }
                    Text(OnboardingConfig.loaderLines[line])
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.opacity)
                        .animation(Motion.step, value: line)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
        }
        .sensoryFeedback(.success, trigger: finished)
        .task {
            let lines = OnboardingConfig.loaderLines.count
            if reduceMotion {
                progress = 1
            } else {
                withAnimation(Motion.build) { progress = 1 }
            }
            for index in 0..<lines {
                line = index
                try? await Task.sleep(for: .seconds(Motion.loaderSeconds / Double(lines)))
            }
            finished += 1
            onFinished()
        }
    }
}
