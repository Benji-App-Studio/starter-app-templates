import SwiftUI

/// A note from Berry while the answers save. (No real-person testimonials in the template.)
struct QuoteStep: View {
    let context: QuizContext
    @State private var progress = 0.0

    var body: some View {
        QuizPage(background: Theme.peach, alignment: .center) {
            Text("\u{201C}")
                .font(.system(size: 72, design: .serif))
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Text("Small, steady changes beat big, short ones. We'll take it one meal at a time, together.")
                .font(Theme.Typeface.displaySmall)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Art("berry-thumbs", height: 170).breathing()
            Text("Berry, your \(AppConfig.name) coach")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.body)
            VStack(spacing: Theme.Spacing.xs) {
                LoadingBar(progress: progress)
                Text("Saving your answers")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
            }
            .padding(.top, Theme.Spacing.md)
        } bar: {
            EmptyView()
        }
        .task {
            withAnimation(.linear(duration: 2.4)) { progress = 1 }
            try? await Task.sleep(for: .seconds(2.6))
            context.next()
        }
    }
}
