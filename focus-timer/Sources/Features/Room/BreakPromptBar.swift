import SwiftUI

/// After a finished batch: YES opens the break timer, NO goes home.
struct BreakPromptBar: View {
    let onYes: () -> Void
    let onNo: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button("YES", action: onYes)
                .buttonStyle(.ink(.cream))
            Button("NO", action: onNo)
                .buttonStyle(.ink(.coral))
        }
        .frame(maxWidth: Theme.Size.cardMaxWidth)
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
