import SwiftUI

/// Berry pulls a cart of food across while the plan "loads", then the quiz moves on by itself.
struct LoaderStep: View {
    let context: QuizContext
    @State private var progress = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            GeometryReader { proxy in
                Art("berry-wagon", height: 150)
                    .frame(width: 180)
                    .offset(x: reduceMotion ? (proxy.size.width - 180) / 2 : (proxy.size.width - 180) * progress)
            }
            .frame(height: 160)
            Text("Building your plan…")
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.ink)
            ProgressView(value: progress)
                .tint(Theme.accent)
                .frame(maxWidth: 220)
            Spacer()
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.skyTint.ignoresSafeArea())
        .task {
            withAnimation(.linear(duration: 2.6)) { progress = 1 }
            try? await Task.sleep(for: .seconds(2.8))
            context.next()
        }
    }
}
