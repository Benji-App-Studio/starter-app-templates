import SwiftUI

/// Shown when the quit date has already passed: an accent title, a small path drawing and what
/// Clearstreak does for someone who has already quit.
struct StayQuitStep: View {
    let onContinue: () -> Void

    private let points = [
        "See what quitting really changes, like the money you save",
        "Learn what to expect and how to handle it",
        "Use the toolbox to get through every craving",
    ]

    var body: some View {
        ScrollView {
            GustStack(alignment: .center, from: 0) {
                Text("Stay a non-smoker")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.accentInk)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Art.exPath.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.hero * 0.5, height: Theme.Size.hero * 0.5)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("You quit smoking, congratulations! It can be a bumpy road sometimes. With \(AppConfig.name), you put **all the odds on your side**:")
                    ForEach(points, id: \.self) { point in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                            Text("–").foregroundStyle(Theme.accentInk).accessibilityHidden(true)
                            Text(point)
                        }
                    }
                }
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", action: onContinue)
    }
}
