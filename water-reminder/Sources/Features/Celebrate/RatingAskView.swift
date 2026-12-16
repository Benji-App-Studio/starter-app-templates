import StoreKit
import SwiftUI

/// After the first character is collected: a friendly ask for a rating, once, on the accent page
/// with the new friend standing big in the middle.
struct RatingAskView: View {
    let critter: Critter

    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer(minLength: Theme.Spacing.lg)
            Image(decorative: critter.imageName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.ratingCharacter, maxHeight: Theme.Size.ratingCharacter)
                .accessibilityHidden(true)
            Spacer(minLength: Theme.Spacing.lg)
            Text("NICE! \(critter.name.uppercased()) IS YOURS")
                .font(Theme.Typeface.label)
                .tracking(0.8)
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
            Text("A few stars from you help a small team make more friends like this.")
                .font(Theme.Typeface.title2)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            PillButton(title: "HIGH FIVE!", systemImage: "hands.clap.fill",
                       height: Theme.Size.pillButtonLarge, font: Theme.Typeface.buttonLarge) {
                dismiss()
                requestReview()
            }
            .frame(minWidth: Theme.Size.pillWidth + Theme.Spacing.section)
            .padding(.top, Theme.Spacing.sm)
            TextAction(title: "NOT NOW", color: .white.opacity(0.8)) { dismiss() }
        }
        .padding(.horizontal, Theme.Spacing.section)
        .padding(.bottom, Theme.Spacing.sm)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.accent)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
