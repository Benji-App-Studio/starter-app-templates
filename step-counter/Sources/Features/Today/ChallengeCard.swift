import SwiftUI

/// The running challenge, or a way to start one.
struct ChallengeCard: View {
    let runs: [ChallengeRun]
    let index: ActivityIndex

    private var active: (run: ChallengeRun, progress: ChallengeProgress)? {
        for run in runs {
            guard let challenge = run.challenge else { continue }
            let progress = ChallengeProgress(run: run, challenge: challenge, index: index)
            if progress.state == .active { return (run, progress) }
        }
        return nil
    }

    var body: some View {
        NavigationLink {
            ChallengesView()
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: active?.progress.challenge.symbol ?? "flag.checkered")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.mint)
                    .frame(width: Theme.Size.rowIcon, height: Theme.Size.rowIcon)
                    .background(Theme.mintSoft, in: .rect(cornerRadius: Theme.Radius.control))
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    if let active {
                        Text(active.progress.challenge.title)
                            .font(Theme.Typeface.headline)
                        Text("\(active.progress.summary) · \(active.progress.daysLeft) days left")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Meter(value: active.progress.fraction, tint: Theme.mint, height: Theme.Size.meter)
                            .padding(.top, Theme.Spacing.xxs)
                    } else {
                        Text("Take on a challenge")
                            .font(Theme.Typeface.headline)
                        Text("Personal goals for a week or a month.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .card()
        }
        .buttonStyle(CardPressStyle())
    }
}
