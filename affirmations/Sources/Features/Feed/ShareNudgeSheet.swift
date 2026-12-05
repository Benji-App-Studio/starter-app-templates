import SwiftUI

/// A half sheet after the third favorite: a nudge to send the line to someone.
struct ShareNudgeSheet: View {
    let onShare: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image("art-hero")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: Theme.Size.spotArt)
                .accessibilityHidden(true)
            StepHeading(title: "Pass it on", subtitle: "A kind line can change someone's afternoon")
            PrimaryButton(title: "Share this affirmation") {
                dismiss()
                onShare()
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.section)
        .padding(.bottom, Theme.Spacing.md)
        .frame(maxHeight: .infinity)
        .background(Backdrop())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
