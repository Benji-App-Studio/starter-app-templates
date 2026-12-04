import SwiftUI

/// A tiny page in one appearance: background, a card and an accent bar.
struct ThemeSwatch: View {
    let scheme: ColorScheme

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            RoundedRectangle(cornerRadius: 4).fill(Theme.surface).frame(height: 28)
            RoundedRectangle(cornerRadius: 4).fill(Theme.surface).frame(height: 18)
            Capsule().fill(Theme.accent).frame(height: 10)
        }
        .padding(Theme.Spacing.xs)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .environment(\.colorScheme, scheme)
    }
}
