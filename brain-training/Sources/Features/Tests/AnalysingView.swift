import SwiftUI

/// A short pause while the report is put together: Pip with a clipboard and a progress line.
struct AnalysingView: View {
    @State private var progress = 0.0

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Mascot(pose: .think, size: Theme.Size.heroArt)
            Text("Working out your results…")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            ProgressView(value: progress)
                .tint(Theme.accent)
                .frame(maxWidth: 240)
        }
        .padding(Theme.Spacing.gutter)
        .onAppear { progress = 1 }
        .motion(.smooth(duration: 2.2), value: progress)
        .accessibilityElement(children: .combine)
    }
}
