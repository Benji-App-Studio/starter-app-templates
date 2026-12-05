import SwiftUI

/// No collections yet: the books painting, what collections are for, and the way to make one.
struct CollectionsEmptyState: View {
    let onCreate: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            Image("art-books")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.spotArt)
                .accessibilityHidden(true)
            StepHeading(
                title: "No collections yet",
                subtitle: "Group the lines you want to keep together, like \"Morning\" or \"Before a big day\"."
            )
            Spacer()
            PrimaryButton(title: "Create collection", action: onCreate)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
    }
}
