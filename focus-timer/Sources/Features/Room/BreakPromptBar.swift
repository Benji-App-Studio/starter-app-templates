import SwiftUI

/// After a finished batch: YES opens the break timer, NO goes home. Stacked and centred, the
/// smaller coral NO under the cream YES.
struct BreakPromptBar: View {
    let onYes: () -> Void
    let onNo: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Button("YES", action: onYes)
                .buttonStyle(.compact(.cream, minWidth: Theme.Size.pairButton))
            Button("NO", action: onNo)
                .buttonStyle(.compact(.coral, height: Theme.Size.smallButton, minWidth: Theme.Size.pairButton))
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
