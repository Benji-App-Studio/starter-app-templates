import StoreKit
import SwiftUI

/// After the first character is collected: a friendly ask for a rating, once.
struct RatingAskView: View {
    let critter: Critter

    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(critter.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 200)
                .padding(.top, Theme.Spacing.xl)
            Text("Enjoying \(AppConfig.name)?")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text("\(critter.name) would love a few stars. A rating helps other people find us.")
                .font(Theme.Typeface.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.secondary)
            Spacer()
            PillButton(title: "SURE, I'LL RATE", systemImage: "hand.raised.fill", expands: true) {
                dismiss()
                requestReview()
            }
            TextAction(title: "NOT NOW") { dismiss() }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
