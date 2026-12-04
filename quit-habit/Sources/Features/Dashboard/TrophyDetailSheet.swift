import SwiftUI

/// A trophy from the grid: the won ones as their celebration, the locked ones with how to win them.
struct TrophyDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let showcase: TrophyShowcase

    var body: some View {
        if let date = showcase.date {
            TrophyCelebrationView(trophy: showcase.trophy, date: date, onClose: close)
        } else {
            VStack(spacing: Theme.Spacing.lg) {
                TrophyBadge(art: showcase.trophy.art, size: Theme.Size.trophyLarge, isLocked: true)
                Text(showcase.trophy.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text("To win it: \(showcase.trophy.reason)")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                PrimaryButton(title: "Got it", action: close)
            }
            .padding(Theme.Spacing.gutter)
            .presentationDetents([.medium, .large])
        }
    }

    private func close() {
        dismiss()
    }
}
