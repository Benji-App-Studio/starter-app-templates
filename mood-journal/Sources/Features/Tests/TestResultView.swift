import StoreKit
import SwiftUI

/// "Your Result": the outcome, what it means, sharing as an image or a link, and a one-time
/// request for a rating after the first result.
struct TestResultView: View {
    @Environment(\.displayScale) private var displayScale
    @Environment(\.requestReview) private var requestReview
    @AppStorage("rating.asked") private var ratingAsked = false
    let test: TestDefinition
    let record: TestRecord
    let done: () -> Void
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let outcome = record.outcomeID.flatMap { id in test.outcomes.first { $0.id == id } } ?? test.outcome(for: record.answers)
        let card = ShareCardView(text: outcome.headline, caption: test.title, art: "pip-stars")
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image(test.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.sm) {
                    Text(outcome.headline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(outcome.detail)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(TestCatalog.disclaimer)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared || reduceMotion ? 0 : Motion.rise)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("Your results are ready to share! Share them your way, directly from \(AppConfig.name).")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                    ShareLink(item: card.image(scale: displayScale),
                              preview: SharePreview(outcome.headline, image: card.image(scale: 1))) {
                        shareLabel("Share Test Result", symbol: "photo")
                    }
                    ShareLink(item: "Try the \(test.title) \(test.kind == .quiz ? "quiz" : "test") on \(AppConfig.name).") {
                        shareLabel("Tell a Friend", symbol: "link")
                    }
                }
                .card()
                if !ratingAsked {
                    ratingCard
                        .transition(.opacity)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .animation(Motion.quick, value: ratingAsked)
        .paperBackground()
        .sensoryFeedback(.success, trigger: appeared) { _, new in new }
        .task {
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(Motion.respecting(reduceMotion, Motion.celebrate)) { appeared = true }
        }
        .navigationTitle("Your Result")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", action: done)
            }
        }
    }

    private func shareLabel(_ title: String, symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.accent)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + 4)
            .background(Theme.accent.opacity(0.1), in: .capsule)
    }

    /// Asks once. The App Store's own sheet takes the rating, and it may choose not to show.
    private var ratingCard: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Enjoying \(AppConfig.name)?")
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
            Text("Your review helps more people find their way to self-discovery.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink.opacity(0.7))
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Rate the app") {
                requestReview()
                ratingAsked = true
            }
            QuietButton(title: "Not now") { ratingAsked = true }
        }
        .frame(maxWidth: .infinity)
        .card(fill: Theme.Tint.sun)
    }
}
