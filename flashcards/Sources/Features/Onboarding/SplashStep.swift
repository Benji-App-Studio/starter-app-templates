import SwiftUI

/// The mark on the accent color for a moment, like the launch of a native app.
struct SplashStep: View {
    let next: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image("art-mark")
                .resizable()
                .scaledToFit()
                .frame(width: 128, height: 128)
                .accessibilityHidden(true)
            Text(AppConfig.name)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.accent.ignoresSafeArea())
        .contentShape(.rect)
        .onTapGesture(perform: next)
        .task {
            try? await Task.sleep(for: .seconds(1.2))
            next()
        }
    }
}
