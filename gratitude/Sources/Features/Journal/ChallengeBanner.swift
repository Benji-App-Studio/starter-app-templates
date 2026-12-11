import SwiftData
import SwiftUI

/// The active challenge on the Journal tab: today's day when it is open, or when the next one unlocks.
struct ChallengeBanner: View {
    @Query(sort: \ChallengeRun.startedAt, order: .reverse) private var runs: [ChallengeRun]

    var body: some View {
        if let run = runs.first(where: \.isActive), let challenge = run.challenge {
            NavigationLink(value: JournalRoute.challenges) {
                HStack(spacing: Theme.Spacing.sm) {
                    ArtImage(challenge.art)
                        .frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(challenge.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                        Text(status(run, total: challenge.days.count))
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                        ProgressView(value: Double(run.daysDone), total: Double(challenge.days.count))
                            .tint(Theme.success)
                            .animation(Motion.value, value: run.daysDone)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                }
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline)
                }
            }
            .buttonStyle(PressStyle(scale: 0.98))
        }
    }

    private func status(_ run: ChallengeRun, total: Int) -> String {
        if let day = run.openDay() {
            return "Day \(day) of \(total) is ready"
        }
        return "Day \(run.daysDone) done. Day \(run.daysDone + 1) unlocks tomorrow"
    }
}
