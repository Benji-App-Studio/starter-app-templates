import SwiftUI

struct GoalReachedBanner: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Label("Daily goal reached", systemImage: "checkmark.seal.fill")
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.mint)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.banner)
            .background(Theme.mintSoft, in: .capsule)
            .transition(Motion.popTransition(reduceMotion: reduceMotion))
    }
}
