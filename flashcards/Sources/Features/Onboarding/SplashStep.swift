import SwiftUI

struct SplashStep: View {
    let next: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image("art-mark")
                .resizable()
                .scaledToFit()
                .frame(width: 140, height: 140)
                .accessibilityHidden(true)
            Text(AppConfig.name)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        .onTapGesture(perform: next)
        .task {
            try? await Task.sleep(for: .seconds(1.2))
            next()
        }
    }
}
