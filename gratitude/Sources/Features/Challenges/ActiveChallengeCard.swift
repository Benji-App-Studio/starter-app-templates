import SwiftUI

/// The running challenge: art, title, a progress bar and what to do today.
struct ActiveChallengeCard: View {
    let run: ChallengeRun
    let challenge: Challenge

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                ArtImage(challenge.art)
                    .frame(width: 72, height: 72)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(challenge.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Text("\(run.daysDone) of \(challenge.days.count) days done")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            ProgressView(value: Double(run.daysDone), total: Double(challenge.days.count))
                .tint(Theme.success)
                .animation(Motion.value, value: run.daysDone)
            Label(status, systemImage: run.openDay() == nil ? "moon.zzz" : "sun.max")
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(run.openDay() == nil ? Theme.secondary : Theme.accent)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Pastel.lilac, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }

    private var status: String {
        if let day = run.openDay() { return "Day \(day) is ready for you" }
        return "Day \(run.daysDone + 1) unlocks tomorrow"
    }
}
