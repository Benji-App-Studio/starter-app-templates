import SwiftUI

/// One challenge in the list, with its progress when it is running.
struct ChallengeRow: View {
    let challenge: Challenge
    let progress: ChallengeProgress?

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: challenge.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: Theme.Size.rowIcon, height: Theme.Size.rowIcon)
                .background(tint.opacity(0.14), in: .rect(cornerRadius: Theme.Radius.control))
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(challenge.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(caption)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                if let progress, progress.state == .active {
                    Meter(value: progress.fraction, tint: Theme.mint, height: Theme.Size.meter)
                        .padding(.top, Theme.Spacing.xxs)
                }
            }
            Spacer(minLength: Theme.Spacing.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private var tint: Color {
        switch progress?.state {
        case .won: Theme.Tier.gold
        case .missed: Theme.muted
        default: Theme.mint
        }
    }

    private var caption: String {
        guard let progress else { return "\(challenge.days) days · \(challenge.detail)" }
        switch progress.state {
        case .active: return "\(progress.summary) · \(progress.daysLeft) days left"
        case .won: return "Completed · \(progress.summary)"
        case .missed: return "Missed · \(progress.summary)"
        }
    }
}
