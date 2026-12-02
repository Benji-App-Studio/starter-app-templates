import SwiftUI

/// The back button, in the same place on every step. Hidden (but holding its space) on the first.
struct OnboardingHeader: View {
    let canGoBack: Bool
    let onBack: () -> Void

    var body: some View {
        HStack {
            Button("Back", systemImage: "chevron.left", action: onBack)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.rect)
                .opacity(canGoBack ? 1 : 0)
                .disabled(!canGoBack)
                .animation(Motion.quick, value: canGoBack)
            Spacer()
        }
    }
}
